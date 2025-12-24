-- Create raw_entries table
create table raw_entries (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null default auth.uid(),
  content text not null,
  processed boolean default false,
  created_at timestamptz default now()
);

-- Create structured_items table
create table structured_items (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users not null default auth.uid(),
  raw_entry_id uuid references raw_entries(id),
  title text,
  type text,
  project text,
  data jsonb,
  created_at timestamptz default now()
);

-- Enable RLS
alter table raw_entries enable row level security;
alter table structured_items enable row level security;

-- Policies for raw_entries
create policy "Users can insert their own raw entries"
  on raw_entries for insert
  with check (auth.uid() = user_id);

create policy "Users can view their own raw entries"
  on raw_entries for select
  using (auth.uid() = user_id);

-- Policies for structured_items
create policy "Users can insert their own structured items"
  on structured_items for insert
  with check (auth.uid() = user_id);

create policy "Users can view their own structured items"
  on structured_items for select
  using (auth.uid() = user_id);
