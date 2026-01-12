package com.cms.api.repository;

import com.cms.api.entity.Program;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.UUID;

@Repository
public interface ProgramRepository extends JpaRepository<Program, UUID> {
    
    @Query("SELECT DISTINCT p FROM Program p " +
           "LEFT JOIN p.topics t " +
           "WHERE (:status IS NULL OR p.status = :status) " +
           "AND (:language IS NULL OR p.languagePrimary = :language) " +
           "AND (:topicId IS NULL OR t.id = :topicId) " +
           "ORDER BY p.publishedAt DESC NULLS LAST")
    Page<Program> findWithFilters(
        @Param("status") Program.ProgramStatus status,
        @Param("language") String language,
        @Param("topicId") UUID topicId,
        Pageable pageable
    );
    
    @Query("SELECT DISTINCT p FROM Program p " +
           "LEFT JOIN p.topics t " +
           "LEFT JOIN p.terms term " +
           "LEFT JOIN term.lessons l " +
           "WHERE p.status = 'published' " +
           "AND l.status = 'published' " +
           "AND (:language IS NULL OR p.languagePrimary = :language) " +
           "AND (:topicId IS NULL OR t.id = :topicId) " +
           "ORDER BY p.publishedAt DESC")
    Page<Program> findPublishedWithPublishedLessons(
        @Param("language") String language,
        @Param("topicId") UUID topicId,
        Pageable pageable
    );
}
