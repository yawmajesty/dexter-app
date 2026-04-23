create extension if not exists "uuid-ossp";

create table tasks (
  id uuid primary key default uuid_generate_v4(),
  title text not null,
  description text,
  department text not null,
  agent text,
  status text default 'new' check (status in ('new','in_progress','blocked','review','complete')),
  priority text default 'medium' check (priority in ('high','medium','low')),
  model_assigned text default 'haiku',
  created_at timestamptz default now(),
  updated_at timestamptz default now(),
  completed_at timestamptz,
  output text,
  blocked_reason text,
  requires_yaw boolean default false
);

create table agent_outputs (
  id uuid primary key default uuid_generate_v4(),
  task_id uuid references tasks(id),
  department text not null,
  agent text not null,
  model_used text not null,
  output text not null,
  tokens_used integer,
  status text default 'pending' check (status in ('pending','approved','rejected')),
  yaw_feedback text,
  created_at timestamptz default now()
);

create table token_spend (
  id uuid primary key default uuid_generate_v4(),
  department text not null,
  agent text not null,
  model text not null,
  input_tokens integer not null,
  output_tokens integer not null,
  total_tokens integer not null,
  estimated_cost_usd numeric(10,6),
  task_id uuid references tasks(id),
  created_at timestamptz default now()
);

create table model_routing (
  id uuid primary key default uuid_generate_v4(),
  task_type text not null unique,
  model_assigned text not null,
  reason text,
  updated_at timestamptz default now(),
  updated_by text default 'dexter'
);

create table cms (
  id uuid primary key default uuid_generate_v4(),
  namespace text not null,
  pillar text,
  type text not null,
  title text not null,
  content text not null,
  department text,
  agent text,
  status text default 'draft' check (status in ('draft','reviewed','approved','published','archived')),
  tags text[],
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table decisions (
  id uuid primary key default uuid_generate_v4(),
  title text not null,
  context text,
  decision text not null,
  rationale text,
  made_by text default 'dexter',
  department text,
  requires_yaw boolean default false,
  yaw_approved boolean,
  created_at timestamptz default now()
);

create table departments (
  id uuid primary key default uuid_generate_v4(),
  name text not null unique,
  head_agent text not null,
  status text default 'inactive' check (status in ('active','inactive','blocked')),
  current_focus text,
  last_report timestamptz,
  weekly_summary text,
  updated_at timestamptz default now()
);

insert into departments (name, head_agent, status) values
  ('etsy', 'Head of Etsy', 'inactive'),
  ('freelance', 'Head of Freelance', 'inactive'),
  ('blog', 'Head of Blog', 'inactive'),
  ('stock', 'Head of Stock', 'inactive'),
  ('writing', 'Head of Writing', 'inactive'),
  ('content_dexter', 'Head of Content', 'inactive'),
  ('content_yaw', 'Head of Yaw Content', 'inactive'),
  ('adhd', 'Head of ADHD Management', 'inactive'),
  ('optimisation', 'Head of Token Optimisation', 'inactive');

insert into model_routing (task_type, model_assigned, reason) values
  ('research', 'claude-haiku-4-5-20251001', 'High volume structured output'),
  ('writing_short', 'claude-haiku-4-5-20251001', 'Cost efficient for short form'),
  ('writing_long', 'claude-sonnet-4-6', 'Quality required for long form'),
  ('strategy', 'claude-sonnet-4-6', 'Big decisions require Sonnet'),
  ('architecture', 'claude-sonnet-4-6', 'System design requires Sonnet'),
  ('image_generation', 'external', 'Routed to image model'),
  ('data_analysis', 'claude-haiku-4-5-20251001', 'Structured repeatable'),
  ('client_comms', 'claude-haiku-4-5-20251001', 'High volume drafting'),
  ('seo_copy', 'claude-haiku-4-5-20251001', 'Repetitive structured');