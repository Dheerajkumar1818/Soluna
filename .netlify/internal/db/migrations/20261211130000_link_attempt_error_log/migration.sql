ALTER TABLE study_attempts ADD COLUMN test_title text;
ALTER TABLE study_preferences ADD COLUMN weekly_attempt_goal integer CHECK (weekly_attempt_goal BETWEEN 1 AND 100);

CREATE TABLE error_log_attempts (
  user_id text NOT NULL,
  attempt_id uuid NOT NULL,
  question_id text NOT NULL,
  submitted_at timestamptz NOT NULL,
  test_title text NOT NULL,
  question jsonb NOT NULL,
  correct_answer integer NOT NULL,
  wrong_answer integer NOT NULL,
  subject text NOT NULL,
  topic text,
  PRIMARY KEY (user_id, attempt_id, question_id),
  FOREIGN KEY (user_id, attempt_id) REFERENCES study_attempts (user_id, id)
);

CREATE TABLE study_morning_visits (
  user_id text NOT NULL,
  day date NOT NULL,
  PRIMARY KEY (user_id, day)
);
