<template>
  <div class="home">
    <el-card class="welcome-card">
      <h2>欢迎使用健身管理系统</h2>
      <p>这是一个功能完善的健身管理系统，可以帮助您管理会员、教练和训练课程。</p>
    </el-card>

    <el-row :gutter="20" class="stats-row">
      <el-col :span="8">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" :size="40" color="#409eff"><User /></el-icon>
            <div class="stat-info">
              <div class="stat-number">{{ memberCount }}</div>
              <div class="stat-label">会员总数</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" :size="40" color="#67c23a"><Avatar /></el-icon>
            <div class="stat-info">
              <div class="stat-number">{{ trainerCount }}</div>
              <div class="stat-label">教练总数</div>
            </div>
          </div>
        </el-card>
      </el-col>
      <el-col :span="8">
        <el-card class="stat-card">
          <div class="stat-content">
            <el-icon class="stat-icon" :size="40" color="#e6a23c"><Calendar /></el-icon>
            <div class="stat-info">
              <div class="stat-number">{{ sessionCount }}</div>
              <div class="stat-label">训练课程</div>
            </div>
          </div>
        </el-card>
      </el-col>
    </el-row>

    <el-card class="info-card">
      <h3>系统功能</h3>
      <el-row :gutter="20">
        <el-col :span="8">
          <div class="feature-item">
            <el-icon :size="30" color="#409eff"><User /></el-icon>
            <h4>会员管理</h4>
            <p>添加、编辑、删除会员信息，查看会员详情</p>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="feature-item">
            <el-icon :size="30" color="#67c23a"><Avatar /></el-icon>
            <h4>教练管理</h4>
            <p>管理教练信息，分配训练课程</p>
          </div>
        </el-col>
        <el-col :span="8">
          <div class="feature-item">
            <el-icon :size="30" color="#e6a23c"><Calendar /></el-icon>
            <h4>训练课程</h4>
            <p>创建和管理训练课程，记录训练数据</p>
          </div>
        </el-col>
      </el-row>
    </el-card>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import { supabase } from '../config/supabase'
import { User, Avatar, Calendar } from '@element-plus/icons-vue'

export default {
  name: 'Home',
  components: {
    User,
    Avatar,
    Calendar
  },
  setup() {
    const memberCount = ref(0)
    const trainerCount = ref(0)
    const sessionCount = ref(0)

    const loadStats = async () => {
      try {
        // 获取会员数量
        const { count: memberCountData } = await supabase
          .from('members')
          .select('*', { count: 'exact', head: true })
        memberCount.value = memberCountData || 0

        // 获取教练数量
        const { count: trainerCountData } = await supabase
          .from('trainers')
          .select('*', { count: 'exact', head: true })
        trainerCount.value = trainerCountData || 0

        // 获取课程数量
        const { count: sessionCountData } = await supabase
          .from('workout_sessions')
          .select('*', { count: 'exact', head: true })
        sessionCount.value = sessionCountData || 0
      } catch (error) {
        console.error('加载统计数据失败:', error)
      }
    }

    onMounted(() => {
      loadStats()
    })

    return {
      memberCount,
      trainerCount,
      sessionCount
    }
  }
}
</script>

<style scoped>
.home {
  max-width: 1200px;
  margin: 0 auto;
}

.welcome-card {
  margin-bottom: 20px;
  text-align: center;
}

.welcome-card h2 {
  color: #303133;
  margin-bottom: 10px;
}

.welcome-card p {
  color: #606266;
  font-size: 16px;
}

.stats-row {
  margin-bottom: 20px;
}

.stat-card {
  height: 120px;
}

.stat-content {
  display: flex;
  align-items: center;
  height: 100%;
}

.stat-icon {
  margin-right: 20px;
}

.stat-info {
  flex: 1;
}

.stat-number {
  font-size: 32px;
  font-weight: bold;
  color: #303133;
  margin-bottom: 5px;
}

.stat-label {
  font-size: 14px;
  color: #909399;
}

.info-card {
  margin-top: 20px;
}

.info-card h3 {
  margin-bottom: 20px;
  color: #303133;
}

.feature-item {
  text-align: center;
  padding: 20px;
}

.feature-item h4 {
  margin: 15px 0 10px;
  color: #303133;
}

.feature-item p {
  color: #606266;
  font-size: 14px;
  line-height: 1.6;
}
</style>

