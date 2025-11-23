# 健身管理系统

一个基于 Vue.js 和 Supabase 的健身管理系统，用于管理会员、教练和训练课程。

## 功能特性

- ✅ 会员管理：添加、编辑、删除会员信息
- ✅ 教练管理：管理教练信息和专长
- ✅ 训练课程管理：创建和管理训练课程，关联会员和教练
- ✅ 数据统计：首页显示会员、教练和课程统计

## 数据库设计

系统使用 Supabase 作为后端数据库，包含以下三张表：

### 1. members（会员表）
- `id` (bigint, primary key)
- `name` (text) - 姓名
- `phone` (text) - 电话
- `email` (text) - 邮箱
- `gender` (text) - 性别 (male/female)
- `age` (integer) - 年龄
- `membership_type` (text) - 会员类型
- `join_date` (date) - 加入日期
- `created_at` (timestamp) - 创建时间

### 2. trainers（教练表）
- `id` (bigint, primary key)
- `name` (text) - 姓名
- `phone` (text) - 电话
- `email` (text) - 邮箱
- `specialty` (text) - 专长
- `experience_years` (integer) - 经验年限
- `certification` (text) - 认证
- `hire_date` (date) - 入职日期
- `created_at` (timestamp) - 创建时间

### 3. workout_sessions（训练课程表）
- `id` (bigint, primary key)
- `member_id` (bigint, foreign key -> members.id) - 会员ID
- `trainer_id` (bigint, foreign key -> trainers.id) - 教练ID
- `session_date` (date) - 训练日期
- `session_time` (time) - 训练时间
- `duration` (integer) - 时长（分钟）
- `workout_type` (text) - 训练类型
- `notes` (text) - 备注
- `created_at` (timestamp) - 创建时间

## 安装和运行

### 1. 安装依赖

```bash
npm install
```

### 2. 配置环境变量

环境变量已配置在 `.env` 文件中：
- `VUE_APP_SUPABASE_URL`: Supabase 项目 URL
- `VUE_APP_SUPABASE_ANON_KEY`: Supabase 匿名密钥

### 3. 在 Supabase 中创建数据库表

登录 Supabase 控制台，在 SQL Editor 中执行以下 SQL 语句创建表：

```sql
-- 创建会员表
CREATE TABLE members (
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
CREATE TABLE trainers (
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
CREATE TABLE workout_sessions (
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

-- 启用 Row Level Security (可选，根据需要配置)
ALTER TABLE members ENABLE ROW LEVEL SECURITY;
ALTER TABLE trainers ENABLE ROW LEVEL SECURITY;
ALTER TABLE workout_sessions ENABLE ROW LEVEL SECURITY;

-- 创建策略允许所有操作（开发环境，生产环境需要更严格的策略）
CREATE POLICY "Allow all operations on members" ON members FOR ALL USING (true);
CREATE POLICY "Allow all operations on trainers" ON trainers FOR ALL USING (true);
CREATE POLICY "Allow all operations on workout_sessions" ON workout_sessions FOR ALL USING (true);
```

### 4. 运行开发服务器

```bash
npm run serve
```

应用将在 `http://localhost:8080` 运行。

## 项目结构

```
src/
├── config/
│   └── supabase.js          # Supabase 客户端配置
├── router/
│   └── index.js             # 路由配置
├── views/
│   ├── Home.vue             # 首页（统计信息）
│   ├── Members.vue          # 会员管理界面
│   ├── Trainers.vue         # 教练管理界面
│   └── Sessions.vue         # 训练课程管理界面
├── App.vue                   # 根组件
└── main.js                   # 应用入口
```

## 技术栈

- **Vue 3** - 前端框架
- **Vue Router** - 路由管理
- **Element Plus** - UI 组件库
- **Supabase** - 后端数据库和 API

## 界面说明

1. **首页**：显示系统统计信息，包括会员总数、教练总数和训练课程数量
2. **会员管理**：可以添加、编辑、删除会员信息
3. **教练管理**：可以添加、编辑、删除教练信息
4. **训练课程管理**：可以创建训练课程，关联会员和教练

## 注意事项

- 确保 Supabase 项目已正确配置
- 数据库表需要按照上述 SQL 语句创建
- 如果启用了 Row Level Security，需要配置相应的策略

