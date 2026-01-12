package com.cms.api.entity;

import io.hypersistence.utils.hibernate.type.array.StringArrayType;
import io.hypersistence.utils.hibernate.type.json.JsonBinaryType;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.Type;
import org.hibernate.annotations.UpdateTimestamp;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Entity
@Table(name = "lessons")
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Lesson {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "term_id", nullable = false)
    private Term term;

    @Column(name = "lesson_number", nullable = false)
    private Integer lessonNumber;

    @Column(nullable = false, length = 500)
    private String title;

    @Enumerated(EnumType.STRING)
    @Column(name = "content_type", nullable = false)
    private ContentType contentType;

    @Column(name = "duration_ms")
    private Integer durationMs;

    @Column(name = "is_paid", nullable = false)
    @Builder.Default
    private Boolean isPaid = false;

    @Column(name = "content_language_primary", nullable = false, length = 10)
    private String contentLanguagePrimary;

    @Type(StringArrayType.class)
    @Column(name = "content_languages_available", nullable = false, columnDefinition = "text[]")
    private String[] contentLanguagesAvailable;

    @Type(JsonBinaryType.class)
    @Column(name = "content_urls_by_language", nullable = false, columnDefinition = "jsonb")
    private Map<String, String> contentUrlsByLanguage;

    @Type(StringArrayType.class)
    @Column(name = "subtitle_languages", columnDefinition = "text[]")
    private String[] subtitleLanguages;

    @Type(JsonBinaryType.class)
    @Column(name = "subtitle_urls_by_language", columnDefinition = "jsonb")
    private Map<String, String> subtitleUrlsByLanguage;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private LessonStatus status = LessonStatus.draft;

    @Column(name = "publish_at")
    private LocalDateTime publishAt;

    @Column(name = "published_at")
    private LocalDateTime publishedAt;

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @OneToMany(mappedBy = "lesson", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<LessonAsset> assets = new ArrayList<>();

    public enum ContentType {
        video, article
    }

    public enum LessonStatus {
        draft, scheduled, published, archived
    }
}
