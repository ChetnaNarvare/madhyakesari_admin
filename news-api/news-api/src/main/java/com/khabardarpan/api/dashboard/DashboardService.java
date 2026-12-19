package com.khabardarpan.api.dashboard;

import com.khabardarpan.api.article.ArticleAdminDtos.ArticleRow;
import com.khabardarpan.api.article.ArticleRepository;
import com.khabardarpan.api.common.ContentStatus;
import com.khabardarpan.api.shorts.ShortRepository;
import com.khabardarpan.api.user.UserRepository;
import com.khabardarpan.api.video.VideoRepository;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.time.ZoneId;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class DashboardService {

    /** "Published today" is counted in Indian time. */
    private static final ZoneId IST = ZoneId.of("Asia/Kolkata");

    public record Dashboard(long published, long scheduled, long drafts, long inReview, long publishedToday,
                            long videos, long shorts, long users, long totalViews,
                            List<ArticleRow> topArticles, List<ArticleRow> recent) {}

    private final ArticleRepository articles;
    private final VideoRepository videos;
    private final ShortRepository shorts;
    private final UserRepository users;

    public DashboardService(ArticleRepository articles, VideoRepository videos, ShortRepository shorts,
                            UserRepository users) {
        this.articles = articles;
        this.videos = videos;
        this.shorts = shorts;
        this.users = users;
    }

    public Dashboard get() {
        OffsetDateTime now = OffsetDateTime.now();
        OffsetDateTime startOfDay = LocalDate.now(IST).atStartOfDay(IST).toOffsetDateTime();
        return new Dashboard(
                articles.countByStatusAndPublishedAtLessThanEqual(ContentStatus.PUBLISHED, now),
                articles.countByStatusAndPublishedAtGreaterThan(ContentStatus.PUBLISHED, now),
                articles.countByStatus(ContentStatus.DRAFT),
                articles.countByStatus(ContentStatus.IN_REVIEW),
                articles.countByStatusAndPublishedAtBetween(ContentStatus.PUBLISHED, startOfDay, now),
                videos.countByStatus(ContentStatus.PUBLISHED),
                shorts.countByStatus(ContentStatus.PUBLISHED),
                users.count(),
                articles.sumViews(),
                articles.findTop5ByStatusOrderByViewCountDesc(ContentStatus.PUBLISHED).stream()
                        .map(ArticleRow::from).toList(),
                articles.findTop5ByOrderByUpdatedAtDesc().stream().map(ArticleRow::from).toList());
    }
}
