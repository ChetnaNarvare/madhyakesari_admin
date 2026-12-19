package com.khabardarpan.api.user;

import com.khabardarpan.api.article.ArticleRepository;
import com.khabardarpan.api.audit.AuditService;
import com.khabardarpan.api.auth.CurrentUser;
import com.khabardarpan.api.common.BadRequestException;
import com.khabardarpan.api.common.ConflictException;
import com.khabardarpan.api.common.NotFoundException;
import com.khabardarpan.api.user.UserAdminDtos.AuthorOption;
import com.khabardarpan.api.user.UserAdminDtos.UserRequest;
import com.khabardarpan.api.user.UserAdminDtos.UserRow;
import java.util.List;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Team management (admins only). Safety rules: you can't lock yourself out, and there is
 * always at least one active admin.
 */
@Service
@Transactional
public class AdminUserService {

    private static final int MIN_PASSWORD = 8;

    private final UserRepository users;
    private final ArticleRepository articles;
    private final PasswordEncoder passwordEncoder;
    private final AuditService audit;

    public AdminUserService(UserRepository users, ArticleRepository articles, PasswordEncoder passwordEncoder,
                            AuditService audit) {
        this.users = users;
        this.articles = articles;
        this.passwordEncoder = passwordEncoder;
        this.audit = audit;
    }

    @Transactional(readOnly = true)
    public List<UserRow> list() {
        return users.findAllByOrderByNameAsc().stream().map(this::row).toList();
    }

    @Transactional(readOnly = true)
    public List<AuthorOption> authors() {
        return users.findByActiveTrueOrderByNameAsc().stream()
                .map(u -> new AuthorOption(u.getId(), u.getName())).toList();
    }

    public UserRow create(UserRequest req, CurrentUser me) {
        String email = req.email().trim();
        if (users.existsByEmailIgnoreCase(email)) throw new ConflictException("This email is already used: " + email);
        if (req.password() == null || req.password().length() < MIN_PASSWORD) {
            throw new BadRequestException("Password must be at least " + MIN_PASSWORD + " characters.");
        }
        User u = new User(req.name().trim(), email, passwordEncoder.encode(req.password()), req.role());
        u.setActive(req.active());
        u = users.save(u);
        audit.log(me.id(), "CREATE", "user", u.getId());
        return row(u);
    }

    public UserRow update(Long id, UserRequest req, CurrentUser me) {
        User u = find(id);
        String email = req.email().trim();
        if (users.existsByEmailIgnoreCaseAndIdNot(email, id)) {
            throw new ConflictException("This email is already used: " + email);
        }
        boolean losingAdmin = u.getRole() == Role.ADMIN && u.isActive()
                && (req.role() != Role.ADMIN || !req.active());
        if (losingAdmin && id.equals(me.id())) {
            throw new BadRequestException("You cannot remove your own admin role or deactivate yourself.");
        }
        if (losingAdmin && users.countByRoleAndActiveTrue(Role.ADMIN) <= 1) {
            throw new BadRequestException("There must be at least one active admin.");
        }
        u.setName(req.name().trim());
        u.setEmail(email);
        u.setRole(req.role());
        u.setActive(req.active());
        if (req.password() != null && !req.password().isBlank()) {
            if (req.password().length() < MIN_PASSWORD) {
                throw new BadRequestException("Password must be at least " + MIN_PASSWORD + " characters.");
            }
            u.setPasswordHash(passwordEncoder.encode(req.password()));
        }
        audit.log(me.id(), "UPDATE", "user", id);
        return row(u);
    }

    /** Users who wrote articles can't be deleted (bylines would break); deactivate them instead. */
    public void delete(Long id, CurrentUser me) {
        if (id.equals(me.id())) throw new BadRequestException("You cannot delete yourself.");
        User u = find(id);
        long count = articles.countByAuthor_Id(id);
        if (count > 0) {
            throw new ConflictException("This person has " + count + " stories. Make the account Inactive instead of deleting it.");
        }
        if (u.getRole() == Role.ADMIN && u.isActive() && users.countByRoleAndActiveTrue(Role.ADMIN) <= 1) {
            throw new BadRequestException("There must be at least one active admin.");
        }
        users.delete(u);
        audit.log(me.id(), "DELETE", "user", id);
    }

    private UserRow row(User u) {
        return new UserRow(u.getId(), u.getName(), u.getEmail(), u.getRole().name(), u.isActive(),
                u.getId() == null ? 0 : articles.countByAuthor_Id(u.getId()));
    }

    private User find(Long id) {
        return users.findById(id).orElseThrow(() -> new NotFoundException("User not found: " + id));
    }
}
