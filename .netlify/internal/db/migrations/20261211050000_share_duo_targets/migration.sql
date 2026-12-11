CREATE TABLE duo_targets (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  space_id uuid NOT NULL REFERENCES duo_spaces ON DELETE CASCADE,
  creator_id text NOT NULL,
  period text NOT NULL CHECK (period IN ('daily', 'weekly')),
  starts_on date NOT NULL,
  title text NOT NULL,
  subject text NOT NULL DEFAULT '',
  description text NOT NULL DEFAULT '',
  deadline time,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX duo_targets_space_period ON duo_targets (space_id, period, starts_on);

CREATE TABLE duo_target_completions (
  target_id uuid NOT NULL REFERENCES duo_targets ON DELETE CASCADE,
  user_id text NOT NULL,
  PRIMARY KEY (target_id, user_id)
);

WITH legacy AS (
  SELECT *, first_value(id) OVER same_target AS shared_id
  FROM study_tasks WHERE space_id IS NOT NULL
  WINDOW same_target AS (
    PARTITION BY space_id, period, starts_on, title, subject, description, deadline, target
    ORDER BY id
  )
), shared AS (
  INSERT INTO duo_targets (id, space_id, creator_id, period, starts_on, title, subject, description, deadline)
  SELECT id, space_id, owner_id, period, starts_on, title, subject, description, deadline
  FROM legacy WHERE id = shared_id
  RETURNING id
)
INSERT INTO duo_target_completions (target_id, user_id)
SELECT DISTINCT shared.id, legacy.owner_id FROM shared JOIN legacy ON legacy.shared_id = shared.id
WHERE legacy.progress = legacy.target;

DELETE FROM study_tasks WHERE space_id IS NOT NULL;
