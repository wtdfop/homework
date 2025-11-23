<template>
  <div class="trainers">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>教练管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>
            添加教练
          </el-button>
        </div>
      </template>

      <el-table :data="trainers" style="width: 100%" v-loading="loading">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="姓名" />
        <el-table-column prop="phone" label="电话" />
        <el-table-column prop="email" label="邮箱" />
        <el-table-column prop="specialty" label="专长" />
        <el-table-column prop="experience_years" label="经验年限" width="100" />
        <el-table-column prop="certification" label="认证" />
        <el-table-column prop="hire_date" label="入职日期" />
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
      width="500px"
    >
      <el-form :model="form" label-width="100px">
        <el-form-item label="姓名">
          <el-input v-model="form.name" />
        </el-form-item>
        <el-form-item label="电话">
          <el-input v-model="form.phone" />
        </el-form-item>
        <el-form-item label="邮箱">
          <el-input v-model="form.email" />
        </el-form-item>
        <el-form-item label="专长">
          <el-input v-model="form.specialty" placeholder="如：力量训练、有氧运动等" />
        </el-form-item>
        <el-form-item label="经验年限">
          <el-input-number v-model="form.experience_years" :min="0" :max="50" />
        </el-form-item>
        <el-form-item label="认证">
          <el-input v-model="form.certification" placeholder="如：ACE认证、NASM认证等" />
        </el-form-item>
        <el-form-item label="入职日期">
          <el-date-picker
            v-model="form.hire_date"
            type="date"
            placeholder="选择日期"
            format="YYYY-MM-DD"
            value-format="YYYY-MM-DD"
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
  name: 'Trainers',
  components: {
    Plus
  },
  setup() {
    const trainers = ref([])
    const loading = ref(false)
    const dialogVisible = ref(false)
    const dialogTitle = ref('添加教练')
    const form = ref({
      name: '',
      phone: '',
      email: '',
      specialty: '',
      experience_years: 0,
      certification: '',
      hire_date: new Date().toISOString().split('T')[0]
    })
    const editingId = ref(null)

    const loadTrainers = async () => {
      loading.value = true
      try {
        const { data, error } = await supabase
          .from('trainers')
          .select('*')
          .order('id', { ascending: false })

        if (error) throw error
        trainers.value = data || []
      } catch (error) {
        ElMessage.error('加载教练数据失败: ' + error.message)
      } finally {
        loading.value = false
      }
    }

    const handleAdd = () => {
      dialogTitle.value = '添加教练'
      editingId.value = null
      form.value = {
        name: '',
        phone: '',
        email: '',
        specialty: '',
        experience_years: 0,
        certification: '',
        hire_date: new Date().toISOString().split('T')[0]
      }
      dialogVisible.value = true
    }

    const handleEdit = (row) => {
      dialogTitle.value = '编辑教练'
      editingId.value = row.id
      form.value = { ...row }
      dialogVisible.value = true
    }

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该教练吗？', '提示', {
          type: 'warning'
        })

        const { error } = await supabase
          .from('trainers')
          .delete()
          .eq('id', row.id)

        if (error) throw error
        ElMessage.success('删除成功')
        loadTrainers()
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
            .from('trainers')
            .update(form.value)
            .eq('id', editingId.value)

          if (error) throw error
          ElMessage.success('更新成功')
        } else {
          // 新增
          const { error } = await supabase
            .from('trainers')
            .insert([form.value])

          if (error) throw error
          ElMessage.success('添加成功')
        }
        dialogVisible.value = false
        loadTrainers()
      } catch (error) {
        ElMessage.error('操作失败: ' + error.message)
      }
    }

    onMounted(() => {
      loadTrainers()
    })

    return {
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
.trainers {
  max-width: 1400px;
  margin: 0 auto;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>

