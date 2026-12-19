package com.khabardarpan.api.audit;

import org.springframework.stereotype.Service;

/** Records admin actions, e.g. ("PUBLISH", "article", 42) by user 3. */
@Service
public class AuditService {

    private final AuditLogRepository repo;

    public AuditService(AuditLogRepository repo) {
        this.repo = repo;
    }

    public void log(Long userId, String action, String entityType, Long entityId) {
        repo.save(new AuditLog(userId, action, entityType, entityId));
    }
}
