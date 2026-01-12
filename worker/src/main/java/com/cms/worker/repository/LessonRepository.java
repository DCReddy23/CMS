package com.cms.worker.repository;

import com.cms.worker.entity.Lesson;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Repository
public interface LessonRepository extends JpaRepository<Lesson, UUID> {
    
    /**
     * Find scheduled lessons ready to publish with pessimistic write lock
     * for concurrency safety
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT l FROM Lesson l " +
           "WHERE l.status = 'scheduled' " +
           "AND l.publishAt <= :now " +
           "ORDER BY l.publishAt ASC")
    List<Lesson> findScheduledLessonsReadyToPublishWithLock(LocalDateTime now);
    
    @Query("SELECT l FROM Lesson l " +
           "WHERE l.term.program.id = :programId " +
           "AND l.status = 'published'")
    List<Lesson> findPublishedByProgramId(UUID programId);
}
