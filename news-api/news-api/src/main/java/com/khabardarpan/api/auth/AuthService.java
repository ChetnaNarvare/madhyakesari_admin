package com.khabardarpan.api.auth;

import com.khabardarpan.api.auth.AuthDtos.LoginResponse;
import com.khabardarpan.api.auth.AuthDtos.UserInfo;
import com.khabardarpan.api.common.UnauthorizedException;
import com.khabardarpan.api.config.NewsProperties;
import com.khabardarpan.api.user.User;
import com.khabardarpan.api.user.UserRepository;
import java.time.Duration;
import java.time.Instant;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class AuthService {

    private static final String WRONG_LOGIN = "Wrong email or password.";

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final JwtEncoder jwtEncoder;
    private final LoginAttemptService attempts;
    private final NewsProperties props;

    public AuthService(UserRepository users, PasswordEncoder passwordEncoder, JwtEncoder jwtEncoder,
                       LoginAttemptService attempts, NewsProperties props) {
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.jwtEncoder = jwtEncoder;
        this.attempts = attempts;
        this.props = props;
    }

    public LoginResponse login(String email, String password) {
        attempts.checkAllowed(email);
        User user = users.findByEmailIgnoreCase(email.trim()).orElse(null);
        boolean ok = user != null && user.isActive() && user.getPasswordHash() != null
                && user.getPasswordHash().startsWith("$2") // demo accounts have no real password
                && passwordEncoder.matches(password, user.getPasswordHash());
        if (!ok) {
            attempts.recordFailure(email);
            throw new UnauthorizedException(WRONG_LOGIN);
        }
        attempts.recordSuccess(email);

        Instant now = Instant.now();
        Instant expires = now.plus(Duration.ofHours(props.jwt().expiryHours()));
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .issuer("news-api")
                .subject(user.getId().toString())
                .issuedAt(now)
                .expiresAt(expires)
                .claim("role", user.getRole().name())
                .claim("name", user.getName())
                .build();
        JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
        String token = jwtEncoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
        return new LoginResponse(token, expires, UserInfo.from(user));
    }

    /** The logged-in user, re-read from the database (so a deactivated account is caught). */
    public UserInfo me(CurrentUser current) {
        User user = users.findById(current.id())
                .filter(User::isActive)
                .orElseThrow(() -> new UnauthorizedException("This account is inactive. Contact an admin."));
        return UserInfo.from(user);
    }
}
