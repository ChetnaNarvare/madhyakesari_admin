package com.khabardarpan.api.shorts;

import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class ShortService {

    private final ShortRepository repo;

    public ShortService(ShortRepository repo) {
        this.repo = repo;
    }

    @Cacheable(cacheNames = "shorts", key = "#size")
    public List<ShortDto> active(int size) {
        return repo.findActive(OffsetDateTime.now(ZoneOffset.UTC), PageRequest.of(0, size)).stream()
                .map(ShortDto::from)
                .toList();
    }
}
