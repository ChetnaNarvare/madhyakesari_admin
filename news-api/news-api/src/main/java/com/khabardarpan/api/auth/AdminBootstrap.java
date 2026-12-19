package com.khabardarpan.api.auth;

import com.khabardarpan.api.config.NewsProperties;
import com.khabardarpan.api.user.Role;
import com.khabardarpan.api.user.User;
import com.khabardarpan.api.user.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

/**
 * On startup: if there is no active admin, creates one from news.bootstrap-admin
 * (ADMIN_EMAIL / ADMIN_PASSWORD), so there is always a way into the admin panel.
 */
@Component
public class AdminBootstrap implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);

    private final UserRepository users;
    private final PasswordEncoder passwordEncoder;
    private final NewsProperties props;

    public AdminBootstrap(UserRepository users, PasswordEncoder passwordEncoder, NewsProperties props) {
        this.users = users;
        this.passwordEncoder = passwordEncoder;
        this.props = props;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (users.countByRoleAndActiveTrue(Role.ADMIN) > 0) return;

        NewsProperties.BootstrapAdmin cfg = props.bootstrapAdmin();
        if (cfg == null || cfg.email() == null || cfg.email().isBlank()
                || cfg.password() == null || cfg.password().length() < 8) {
            log.warn("No active admin exists and ADMIN_EMAIL / ADMIN_PASSWORD (min 8 chars) are not set.");
            return;
        }
        String hash = passwordEncoder.encode(cfg.password());
        User admin = users.findByEmailIgnoreCase(cfg.email()).orElse(null);
        if (admin == null) {
            admin = new User(cfg.name() == null ? "Admin" : cfg.name(), cfg.email().trim(), hash, Role.ADMIN);
        } else {
            admin.setPasswordHash(hash);
            admin.setRole(Role.ADMIN);
            admin.setActive(true);
        }
        users.save(admin);
        log.info("Created first admin account: {}  (change its password in the admin panel)", cfg.email());
    }
}
