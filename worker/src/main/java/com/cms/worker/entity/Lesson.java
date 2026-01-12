package com.cms.worker.entity;

import io.hypersistence.utils.hibernate.type.array.StringArrayType;
import io.hypersistence.utils.hibernate.type.json.JsonBinaryType;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Type;

import java.time.LocalDateTime;
import java.util.Map;
import java.util.UUID;

@Entity
@Table(name = "lessons")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Lesson {

    @Id
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "term_id")
    private Term term;

    @Column(name = "lesson_number")
    private Integer lessonNumber;

    private String title;

    @Enumerated(EnumType.STRING)
    @Column(name = "content_type")
    private ContentType contentType;

    @Column(name = "duration_ms")
    private Integer durationMs;

    @Column(name = "is_paid")
    private Boolean isPaid;

    @Column(name = "content_language_primary")
    private String contentLanguagePrimary;

    @Type(StringArrayType.class)
    @Column(name = "content_languages_available", columnDefinition = "text[]")
    private String[] contentLanguagesAvailable;

    @Type(JsonBinaryType.class)
    @Column(name = "content_urls_by_language", columnDefinition = "jsonb")
    private Map<String, String> contentUrlsByLanguage;

    @Enumerated(EnumType.STRING)
    private LessonStatus status;

    @Column(name = "publish_at")
    private LocalDateTime publishAt;

    @Column(name = "published_at")
    private LocalDateTime publishedAt;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    public enum ContentType {
        video, article
    }

    public enum LessonStatus {
        draft, scheduled, published, archived
    }
}
