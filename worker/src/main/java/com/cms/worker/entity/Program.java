package com.cms.worker.entity;

import io.hypersistence.utils.hibernate.type.array.StringArrayType;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Type;

import java.time.LocalDateTime;
import java.util.UUID;

@Entity
@Table(name = "programs")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Program {

    @Id
    private UUID id;

    private String title;

    private String description;

    @Column(name = "language_primary")
    private String languagePrimary;

    @Type(StringArrayType.class)
    @Column(name = "languages_available", columnDefinition = "text[]")
    private String[] languagesAvailable;

    @Enumerated(EnumType.STRING)
    private ProgramStatus status;

    @Column(name = "published_at")
    private LocalDateTime publishedAt;

    @Column(name = "created_at")
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    public enum ProgramStatus {
        draft, published, archived
    }
}
