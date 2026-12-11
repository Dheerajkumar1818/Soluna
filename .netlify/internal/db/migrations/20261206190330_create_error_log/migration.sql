CREATE TABLE "error_log" (
	"user_id" text,
	"question_id" text,
	"wrong_answer" integer,
	"note" text DEFAULT '' NOT NULL,
	"added_at" timestamp with time zone NOT NULL,
	CONSTRAINT "error_log_pkey" PRIMARY KEY("user_id","question_id")
);
