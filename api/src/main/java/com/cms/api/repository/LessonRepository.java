package com.cms.api.repository;

import com.cms.api.entity.Lesson;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Repository
public interface LessonRepository extends JpaRepository<Lesson, UUID> {
    
    @Query("SELECT l FROM Lesson l " +
           "WHERE l.status = 'scheduled' " +
           "AND l.publishAt <= :now " +
           "ORDER BY l.publishAt ASC")
    List<Lesson> findScheduledLessonsReadyToPublish(LocalDateTime now);
    
    @Query("SELECT l FROM Lesson l " +
           "WHERE l.term.program.id = :programId " +
           "AND l.status = 'published'")
    List<Lesson> findPublishedByProgramId(UUID programId);
    
    List<Lesson> findByTermIdOrderByLessonNumberAsc(UUID termId);
}
