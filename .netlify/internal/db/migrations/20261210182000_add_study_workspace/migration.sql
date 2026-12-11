CREATE TABLE study_preferences (
  user_id text PRIMARY KEY,
  mode text NOT NULL DEFAULT 'individual' CHECK (mode IN ('individual', 'duo')),
  exam_name text NOT NULL DEFAULT 'BPSC CCE',
  exam_date date
);
CREATE TABLE duo_spaces (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  member_invites boolean NOT NULL DEFAULT false,
  show_progress boolean NOT NULL DEFAULT true,
  weekly boolean NOT NULL DEFAULT true,
  discussion boolean NOT NULL DEFAULT true,
  practice boolean NOT NULL DEFAULT true
);
CREATE TABLE duo_members (
  user_id text PRIMARY KEY,
  space_id uuid NOT NULL REFERENCES duo_spaces ON DELETE CASCADE,
  name text NOT NULL,
  email text NOT NULL,
  role text NOT NULL CHECK (role IN ('owner', 'admin', 'member')),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX duo_members_space ON duo_members (space_id);
CREATE UNIQUE INDEX duo_one_owner ON duo_members (space_id) WHERE role = 'owner';
CREATE TABLE duo_invites (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  space_id uuid NOT NULL REFERENCES duo_spaces ON DELETE CASCADE,
  sender_id text NOT NULL,
  sender_name text NOT NULL,
  recipient_id text NOT NULL,
  recipient_email text NOT NULL,
  status text NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'accepted', 'rejected', 'cancelled')),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX duo_invites_pending ON duo_invites (space_id, recipient_id) WHERE status = 'pending';
CREATE INDEX duo_invites_space ON duo_invites (space_id, created_at DESC);
CREATE TABLE study_notifications (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id text NOT NULL,
  invite_id uuid REFERENCES duo_invites ON DELETE SET NULL,
  kind text NOT NULL,
  body text NOT NULL,
  read_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX study_notifications_user ON study_notifications (user_id, created_at DESC);
CREATE INDEX study_notifications_unread ON study_notifications (user_id) WHERE read_at IS NULL;
CREATE TABLE study_tasks (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  space_id uuid REFERENCES duo_spaces ON DELETE CASCADE,
  owner_id text NOT NULL,
  owner_name text NOT NULL,
  period text NOT NULL CHECK (period IN ('daily', 'weekly')),
  starts_on date NOT NULL,
  title text NOT NULL,
  subject text NOT NULL DEFAULT '',
  description text NOT NULL DEFAULT '',
  target integer NOT NULL CHECK (target > 0),
  progress integer NOT NULL CHECK (progress >= 0 AND progress <= target),
  deadline time,
  CHECK (space_id IS NOT NULL OR period = 'weekly')
);
CREATE INDEX study_tasks_space ON study_tasks (space_id, period, starts_on);
CREATE INDEX study_tasks_personal ON study_tasks (owner_id, starts_on) WHERE space_id IS NULL;
CREATE TABLE duo_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  space_id uuid NOT NULL REFERENCES duo_spaces ON DELETE CASCADE,
  sender_id text NOT NULL,
  sender_name text NOT NULL,
  body text NOT NULL,
  attachment_name text,
  attachment_type text,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX duo_messages_space ON duo_messages (space_id, created_at DESC, id DESC);
CREATE TABLE duo_sessions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  space_id uuid NOT NULL REFERENCES duo_spaces ON DELETE CASCADE,
  creator_id text NOT NULL,
  creator_name text NOT NULL,
  collection text NOT NULL,
  title text NOT NULL,
  question_ids jsonb NOT NULL,
  minutes integer NOT NULL CHECK (minutes > 0),
  status text NOT NULL DEFAULT 'open' CHECK (status IN ('open', 'closed')),
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX duo_sessions_space ON duo_sessions (space_id, created_at DESC);
CREATE TABLE study_attempts (
  id uuid NOT NULL,
  user_id text NOT NULL,
  session_id uuid REFERENCES duo_sessions ON DELETE SET NULL,
  question_ids jsonb NOT NULL,
  answers jsonb NOT NULL DEFAULT '{}',
  position integer NOT NULL DEFAULT 0,
  bookmarks jsonb NOT NULL DEFAULT '{}',
  metrics jsonb,
  started_at timestamptz NOT NULL DEFAULT now(),
  submitted_at timestamptz,
  PRIMARY KEY (user_id, id),
  UNIQUE (session_id, user_id)
);
CREATE INDEX study_attempts_session ON study_attempts (session_id);
CREATE INDEX study_attempts_personal ON study_attempts (user_id, submitted_at DESC) WHERE submitted_at IS NOT NULL;
