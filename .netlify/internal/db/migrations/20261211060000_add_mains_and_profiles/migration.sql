ALTER TABLE duo_sessions ADD COLUMN test_mode text NOT NULL DEFAULT 'mock'
  CHECK (test_mode IN ('mock', 'practice', 'revision'));
ALTER TABLE duo_sessions ADD COLUMN untimed boolean NOT NULL DEFAULT false;

CREATE TABLE study_profiles (
  user_id text PRIMARY KEY,
  nickname text NOT NULL,
  avatar_key uuid
);

CREATE TABLE mains_completions (
  space_id uuid NOT NULL REFERENCES duo_spaces ON DELETE CASCADE,
  user_id text NOT NULL,
  schedule_day integer NOT NULL CHECK (schedule_day BETWEEN 1 AND 37),
  question integer NOT NULL CHECK (question BETWEEN 1 AND 5),
  PRIMARY KEY (space_id, user_id, schedule_day, question)
);
