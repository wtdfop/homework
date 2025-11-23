<template>
  <div class="sessions">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>训练课程管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>
            添加课程
          </el-button>
        </div>
      </template>

      <el-table :data="sessions" style="width: 100%" v-loading="loading">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="member_name" label="会员姓名" />
        <el-table-column prop="trainer_name" label="教练姓名" />
        <el-table-column prop="session_date" label="训练日期" />
        <el-table-column prop="session_time" label="训练时间" />
        <el-table-column prop="duration" label="时长(分钟)" width="120" />
        <el-table-column prop="workout_type" label="训练类型" />
        <el-table-column prop="notes" label="备注" show-overflow-tooltip />
        <el-table-column label="操作" width="180">
          <template #default="scope">
            <el-button size="small" @click="handleEdit(scope.row)">编辑</el-button>
            <el-button size="small" type="danger" @click="handleDelete(scope.row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </el-card>

    <!-- 添加/编辑对话框 -->
    <el-dialog
      :title="dialogTitle"
      v-model="dialogVisible"
      width="600px"
    >
      <el-form :model="form" label-width="100px">
        <el-form-item label="会员">
          <el-select v-model="form.member_id" placeholder="请选择会员" style="width: 100%">
            <el-option
              v-for="member in members"
              :key="member.id"
              :label="member.name"
              :value="member.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="教练">
          <el-select v-model="form.trainer_id" placeholder="请选择教练" style="width: 100%">
            <el-option
              v-for="trainer in trainers"
              :key="trainer.id"
              :label="trainer.name"
              :value="trainer.id"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="训练日期">
          <el-date-picker
            v-model="form.session_date"
            type="date"
            placeholder="选择日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="训练时间">
          <el-time-picker
            v-model="form.session_time"
            placeholder="选择时间"
            format="HH:mm"
            value-format="HH:mm"
            style="width: 100%"
          />
        </el-form-item>
        <el-form-item label="时长(分钟)">
          <el-input-number v-model="form.duration" :min="15" :max="180" :step="15" />
        </el-form-item>
        <el-form-item label="训练类型">
          <el-select v-model="form.workout_type" placeholder="请选择" style="width: 100%">
            <el-option label="力量训练" value="力量训练" />
            <el-option label="有氧运动" value="有氧运动" />
            <el-option label="柔韧性训练" value="柔韧性训练" />
            <el-option label="综合训练" value="综合训练" />
            <el-option label="康复训练" value="康复训练" />
          </el-select>
        </el-form-item>
        <el-form-item label="备注">
          <el-input
            v-model="form.notes"
            type="textarea"
            :rows="3"
            placeholder="请输入备注信息"
          />
        </el-form-item>
      </el-form>
      <template #footer>
        <el-button @click="dialogVisible = false">取消</el-button>
        <el-button type="primary" @click="handleSubmit">确定</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script>
import { ref, onMounted } from 'vue'
import { supabase } from '../config/supabase'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Plus } from '@element-plus/icons-vue'

export default {
  name: 'Sessions',
  components: {
    Plus
  },
  setup() {
    const sessions = ref([])
    const members = ref([])
    const trainers = ref([])
    const loading = ref(false)
    const dialogVisible = ref(false)
    const dialogTitle = ref('添加课程')
    const form = ref({
      member_id: null,
      trainer_id: null,
      session_date: new Date().toISOString().split('T')[0],
      session_time: '09:00',
      duration: 60,
      workout_type: '综合训练',
      notes: ''
    })
    const editingId = ref(null)

    const loadSessions = async () => {
      loading.value = true
      try {
        const { data, error } = await supabase
          .from('workout_sessions')
          .select(`
            *,
            members!workout_sessions_member_id_fkey(name),
            trainers!workout_sessions_trainer_id_fkey(name)
          `)
          .order('id', { ascending: false })

        if (error) throw error

        // 处理数据，添加会员和教练名称
        sessions.value = (data || []).map(session => ({
          ...session,
          member_name: session.members?.name || '未知',
          trainer_name: session.trainers?.name || '未知'
        }))
      } catch (error) {
        ElMessage.error('加载课程数据失败: ' + error.message)
      } finally {
        loading.value = false
      }
    }

    const loadMembers = async () => {
      try {
        const { data, error } = await supabase
          .from('members')
          .select('id, name')
          .order('name')

        if (error) throw error
        members.value = data || []
      } catch (error) {
        console.error('加载会员列表失败:', error)
      }
    }

    const loadTrainers = async () => {
      try {
        const { data, error } = await supabase
          .from('trainers')
          .select('id, name')
          .order('name')

        if (error) throw error
        trainers.value = data || []
      } catch (error) {
        console.error('加载教练列表失败:', error)
      }
    }

    const handleAdd = () => {
      dialogTitle.value = '添加课程'
      editingId.value = null
      form.value = {
        member_id: null,
        trainer_id: null,
        session_date: new Date().toISOString().split('T')[0],
        session_time: '09:00',
        duration: 60,
        workout_type: '综合训练',
        notes: ''
      }
      dialogVisible.value = true
    }

    const handleEdit = (row) => {
      dialogTitle.value = '编辑课程'
      editingId.value = row.id
      form.value = {
        member_id: row.member_id,
        trainer_id: row.trainer_id,
        session_date: row.session_date,
        session_time: row.session_time,
        duration: row.duration,
        workout_type: row.workout_type,
        notes: row.notes || ''
      }
      dialogVisible.value = true
    }

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该课程吗？', '提示', {
          type: 'warning'
        })

        const { error } = await supabase
          .from('workout_sessions')
          .delete()
          .eq('id', row.id)

        if (error) throw error
        ElMessage.success('删除成功')
        loadSessions()
      } catch (error) {
        if (error !== 'cancel') {
          ElMessage.error('删除失败: ' + error.message)
        }
      }
    }

    const handleSubmit = async () => {
      try {
        if (editingId.value) {
          // 更新
          const { error } = await supabase
            .from('workout_sessions')
            .update(form.value)
            .eq('id', editingId.value)

          if (error) throw error
          ElMessage.success('更新成功')
        } else {
          // 新增
          const { error } = await supabase
            .from('workout_sessions')
            .insert([form.value])

          if (error) throw error
          ElMessage.success('添加成功')
        }
        dialogVisible.value = false
        loadSessions()
      } catch (error) {
        ElMessage.error('操作失败: ' + error.message)
      }
    }

    onMounted(() => {
      loadSessions()
      loadMembers()
      loadTrainers()
    })

    return {
      sessions,
      members,
      trainers,
      loading,
      dialogVisible,
      dialogTitle,
      form,
      handleAdd,
      handleEdit,
      handleDelete,
      handleSubmit
    }
  }
}
</script>

<style scoped>
.sessions {
  max-width: 1400px;
  margin: 0 auto;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>

