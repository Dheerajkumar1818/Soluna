ALTER TABLE "error_log" ADD COLUMN "account_email" text;--> statement-breakpoint
ALTER TABLE "error_log" ADD COLUMN "mastered" boolean DEFAULT false NOT NULL;