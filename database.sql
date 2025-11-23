-- 健身管理系统数据库表结构
-- 在 Supabase SQL Editor 中执行此脚本

-- 创建会员表
CREATE TABLE IF NOT EXISTS members (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT,
  email TEXT,
  gender TEXT CHECK (gender IN ('male', 'female')),
  age INTEGER,
  membership_type TEXT,
  join_date DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建教练表
CREATE TABLE IF NOT EXISTS trainers (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT,
  email TEXT,
  specialty TEXT,
  experience_years INTEGER DEFAULT 0,
  certification TEXT,
  hire_date DATE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 创建训练课程表
CREATE TABLE IF NOT EXISTS workout_sessions (
  id BIGSERIAL PRIMARY KEY,
  member_id BIGINT REFERENCES members(id) ON DELETE CASCADE,
  trainer_id BIGINT REFERENCES trainers(id) ON DELETE CASCADE,
  session_date DATE NOT NULL,
  session_time TIME NOT NULL,
  duration INTEGER DEFAULT 60,
  workout_type TEXT,
  notes TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 启用 Row Level Security
ALTER TABLE members ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainers ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_sessions ENABLE ROW LEVEL SECURITY;

-- 创建策略允许所有操作（开发环境）
-- 生产环境建议使用更严格的策略
CREATE POLICY "Allow all operations on members" 
  ON members FOR ALL 
  USING (true) 
  WITH CHECK (true);

CREATE POLICY "Allow all operations on trainers" 
  ON trainers FOR ALL 
  USING (true) 
  WITH CHECK (true);

CREATE POLICY "Allow all operations on workout_sessions" 
  ON workout_sessions FOR ALL 
  USING (true) 
  WITH CHECK (true);

-- 创建索引以提高查询性能
CREATE INDEX IF NOT EXISTS idx_workout_sessions_member_id ON workout_sessions(member_id);
CREATE INDEX IF NOT EXISTS idx_workout_sessions_trainer_id ON workout_sessions(trainer_id);
CREATE INDEX IF NOT EXISTS idx_workout_sessions_date ON workout_sessions(session_date);

