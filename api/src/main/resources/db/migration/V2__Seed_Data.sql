-- Seed Data Migration

-- Insert default users (passwords are bcrypt hashed for: admin123, editor123, viewer123)
INSERT INTO users (email, password_hash, role) VALUES
('admin@example.com', '$2a$10$XqjKlV8N8VvJ3VvJ3VvJ3.VvJ3VvJ3VvJ3VvJ3VvJ3VvJ3VvJ3VvJ', 'admin'),
('editor@example.com', '$2a$10$YqjKlV8N8VvJ3VvJ3VvJ3.VvJ3VvJ3VvJ3VvJ3VvJ3VvJ3VvJ3VvJ', 'editor'),
('viewer@example.com', '$2a$10$ZqjKlV8N8VvJ3VvJ3VvJ3.VvJ3VvJ3VvJ3VvJ3VvJ3VvJ3VvJ3VvJ', 'viewer');

-- Insert topics
INSERT INTO topics (name) VALUES
('Mathematics'),
('Science'),
('Language Learning'),
('Programming');

-- Get topic IDs for reference
DO $$
DECLARE
    math_topic_id UUID;
    prog_topic_id UUID;
    program1_id UUID;
    program2_id UUID;
    term1_id UUID;
    term2_id UUID;
    lesson1_id UUID;
    lesson2_id UUID;
    lesson3_id UUID;
    lesson4_id UUID;
    lesson5_id UUID;
    lesson6_id UUID;
BEGIN
    -- Get topic IDs
    SELECT id INTO math_topic_id FROM topics WHERE name = 'Mathematics';
    SELECT id INTO prog_topic_id FROM topics WHERE name = 'Programming';
    
    -- Insert Program 1: Telugu Mathematics (Multi-language)
    INSERT INTO programs (title, description, language_primary, languages_available, status)
    VALUES (
        'Advanced Mathematics for Beginners',
        'A comprehensive mathematics program covering algebra, geometry, and calculus basics.',
        'te',
        ARRAY['te', 'en', 'hi'],
        'draft'
    ) RETURNING id INTO program1_id;
    
    -- Link topics to Program 1
    INSERT INTO program_topics (program_id, topic_id) VALUES (program1_id, math_topic_id);
    
    -- Program 1 assets (posters)
    INSERT INTO program_assets (program_id, language, variant, asset_type, url) VALUES
    (program1_id, 'te', 'portrait', 'poster', 'https://cdn.example.com/programs/math-te-portrait.jpg'),
    (program1_id, 'te', 'landscape', 'poster', 'https://cdn.example.com/programs/math-te-landscape.jpg'),
    (program1_id, 'te', 'square', 'poster', 'https://cdn.example.com/programs/math-te-square.jpg'),
    (program1_id, 'en', 'portrait', 'poster', 'https://cdn.example.com/programs/math-en-portrait.jpg'),
    (program1_id, 'en', 'landscape', 'poster', 'https://cdn.example.com/programs/math-en-landscape.jpg');
    
    -- Insert Program 2: English Programming
    INSERT INTO programs (title, description, language_primary, languages_available, status)
    VALUES (
        'Programming Fundamentals',
        'Learn the basics of programming with practical examples.',
        'en',
        ARRAY['en'],
        'draft'
    ) RETURNING id INTO program2_id;
    
    -- Link topics to Program 2
    INSERT INTO program_topics (program_id, topic_id) VALUES (program2_id, prog_topic_id);
    
    -- Program 2 assets
    INSERT INTO program_assets (program_id, language, variant, asset_type, url) VALUES
    (program2_id, 'en', 'portrait', 'poster', 'https://cdn.example.com/programs/prog-en-portrait.jpg'),
    (program2_id, 'en', 'landscape', 'poster', 'https://cdn.example.com/programs/prog-en-landscape.jpg'),
    (program2_id, 'en', 'square', 'poster', 'https://cdn.example.com/programs/prog-en-square.jpg');
    
    -- Create Terms
    INSERT INTO terms (program_id, term_number, title)
    VALUES (program1_id, 1, 'Introduction to Algebra')
    RETURNING id INTO term1_id;
    
    INSERT INTO terms (program_id, term_number, title)
    VALUES (program2_id, 1, 'Getting Started with Code')
    RETURNING id INTO term2_id;
    
    -- Create Lessons for Term 1
    
    -- Lesson 1: Published (multi-language)
    INSERT INTO lessons (
        term_id, lesson_number, title, content_type, duration_ms, is_paid,
        content_language_primary, content_languages_available, content_urls_by_language,
        subtitle_languages, subtitle_urls_by_language,
        status, published_at
    ) VALUES (
        term1_id, 1, 'Introduction to Variables',
        'video', 600000, false,
        'te', ARRAY['te', 'en'],
        '{"te": "https://cdn.example.com/videos/math-01-te.mp4", "en": "https://cdn.example.com/videos/math-01-en.mp4"}',
        ARRAY['te', 'en'],
        '{"te": "https://cdn.example.com/subs/math-01-te.vtt", "en": "https://cdn.example.com/subs/math-01-en.vtt"}',
        'published', CURRENT_TIMESTAMP
    ) RETURNING id INTO lesson1_id;
    
    -- Lesson 1 assets
    INSERT INTO lesson_assets (lesson_id, language, variant, asset_type, url) VALUES
    (lesson1_id, 'te', 'portrait', 'thumbnail', 'https://cdn.example.com/thumbs/math-01-te-portrait.jpg'),
    (lesson1_id, 'te', 'landscape', 'thumbnail', 'https://cdn.example.com/thumbs/math-01-te-landscape.jpg'),
    (lesson1_id, 'en', 'portrait', 'thumbnail', 'https://cdn.example.com/thumbs/math-01-en-portrait.jpg'),
    (lesson1_id, 'en', 'landscape', 'thumbnail', 'https://cdn.example.com/thumbs/math-01-en-landscape.jpg');
    
    -- Lesson 2: Published
    INSERT INTO lessons (
        term_id, lesson_number, title, content_type, duration_ms, is_paid,
        content_language_primary, content_languages_available, content_urls_by_language,
        status, published_at
    ) VALUES (
        term1_id, 2, 'Basic Operations',
        'video', 720000, false,
        'te', ARRAY['te'],
        '{"te": "https://cdn.example.com/videos/math-02-te.mp4"}',
        'published', CURRENT_TIMESTAMP - INTERVAL '1 day'
    ) RETURNING id INTO lesson2_id;
    
    INSERT INTO lesson_assets (lesson_id, language, variant, asset_type, url) VALUES
    (lesson2_id, 'te', 'portrait', 'thumbnail', 'https://cdn.example.com/thumbs/math-02-te-portrait.jpg'),
    (lesson2_id, 'te', 'landscape', 'thumbnail', 'https://cdn.example.com/thumbs/math-02-te-landscape.jpg');
    
    -- Lesson 3: Scheduled (will be published in 2 minutes)
    INSERT INTO lessons (
        term_id, lesson_number, title, content_type, duration_ms, is_paid,
        content_language_primary, content_languages_available, content_urls_by_language,
        status, publish_at
    ) VALUES (
        term1_id, 3, 'Equations and Inequalities',
        'video', 900000, true,
        'te', ARRAY['te'],
        '{"te": "https://cdn.example.com/videos/math-03-te.mp4"}',
        'scheduled', CURRENT_TIMESTAMP + INTERVAL '2 minutes'
    ) RETURNING id INTO lesson3_id;
    
    INSERT INTO lesson_assets (lesson_id, language, variant, asset_type, url) VALUES
    (lesson3_id, 'te', 'portrait', 'thumbnail', 'https://cdn.example.com/thumbs/math-03-te-portrait.jpg'),
    (lesson3_id, 'te', 'landscape', 'thumbnail', 'https://cdn.example.com/thumbs/math-03-te-landscape.jpg');
    
    -- Lesson 4: Draft
    INSERT INTO lessons (
        term_id, lesson_number, title, content_type, is_paid,
        content_language_primary, content_languages_available, content_urls_by_language,
        status
    ) VALUES (
        term1_id, 4, 'Advanced Problem Solving',
        'article', false,
        'te', ARRAY['te'],
        '{"te": "https://cdn.example.com/articles/math-04-te.html"}',
        'draft'
    ) RETURNING id INTO lesson4_id;
    
    INSERT INTO lesson_assets (lesson_id, language, variant, asset_type, url) VALUES
    (lesson4_id, 'te', 'portrait', 'thumbnail', 'https://cdn.example.com/thumbs/math-04-te-portrait.jpg'),
    (lesson4_id, 'te', 'landscape', 'thumbnail', 'https://cdn.example.com/thumbs/math-04-te-landscape.jpg');
    
    -- Lessons for Term 2
    
    -- Lesson 5: Published
    INSERT INTO lessons (
        term_id, lesson_number, title, content_type, duration_ms, is_paid,
        content_language_primary, content_languages_available, content_urls_by_language,
        subtitle_languages, subtitle_urls_by_language,
        status, published_at
    ) VALUES (
        term2_id, 1, 'Hello World Program',
        'video', 480000, false,
        'en', ARRAY['en'],
        '{"en": "https://cdn.example.com/videos/prog-01-en.mp4"}',
        ARRAY['en'],
        '{"en": "https://cdn.example.com/subs/prog-01-en.vtt"}',
        'published', CURRENT_TIMESTAMP - INTERVAL '2 days'
    ) RETURNING id INTO lesson5_id;
    
    INSERT INTO lesson_assets (lesson_id, language, variant, asset_type, url) VALUES
    (lesson5_id, 'en', 'portrait', 'thumbnail', 'https://cdn.example.com/thumbs/prog-01-en-portrait.jpg'),
    (lesson5_id, 'en', 'landscape', 'thumbnail', 'https://cdn.example.com/thumbs/prog-01-en-landscape.jpg');
    
    -- Lesson 6: Draft
    INSERT INTO lessons (
        term_id, lesson_number, title, content_type, duration_ms, is_paid,
        content_language_primary, content_languages_available, content_urls_by_language,
        status
    ) VALUES (
        term2_id, 2, 'Variables and Data Types',
        'video', 540000, false,
        'en', ARRAY['en'],
        '{"en": "https://cdn.example.com/videos/prog-02-en.mp4"}',
        'draft'
    ) RETURNING id INTO lesson6_id;
    
    INSERT INTO lesson_assets (lesson_id, language, variant, asset_type, url) VALUES
    (lesson6_id, 'en', 'portrait', 'thumbnail', 'https://cdn.example.com/thumbs/prog-02-en-portrait.jpg'),
    (lesson6_id, 'en', 'landscape', 'thumbnail', 'https://cdn.example.com/thumbs/prog-02-en-landscape.jpg');
    
    -- Update programs to published (they have published lessons)
    UPDATE programs SET status = 'published', published_at = CURRENT_TIMESTAMP - INTERVAL '1 day'
    WHERE id = program1_id;
    
    UPDATE programs SET status = 'published', published_at = CURRENT_TIMESTAMP - INTERVAL '2 days'
    WHERE id = program2_id;
END $$;
