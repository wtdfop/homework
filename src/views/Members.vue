<template>
  <div class="members">
    <el-card>
      <template #header>
        <div class="card-header">
          <span>会员管理</span>
          <el-button type="primary" @click="handleAdd">
            <el-icon><Plus /></el-icon>
            添加会员
          </el-button>
        </div>
      </template>

      <el-table :data="members" style="width: 100%" v-loading="loading">
        <el-table-column prop="id" label="ID" width="80" />
        <el-table-column prop="name" label="姓名" />
        <el-table-column prop="phone" label="电话" />
        <el-table-column prop="email" label="邮箱" />
        <el-table-column prop="gender" label="性别" width="80">
          <template #default="scope">
            {{ scope.row.gender === 'male' ? '男' : '女' }}
          </template>
        </el-table-column>
        <el-table-column prop="age" label="年龄" width="80" />
        <el-table-column prop="membership_type" label="会员类型" />
        <el-table-column prop="join_date" label="加入日期" />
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
        <el-form-item label="性别">
          <el-radio-group v-model="form.gender">
            <el-radio label="male">男</el-radio>
            <el-radio label="female">女</el-radio>
          </el-radio-group>
        </el-form-item>
        <el-form-item label="年龄">
          <el-input-number v-model="form.age" :min="1" :max="100" />
        </el-form-item>
        <el-form-item label="会员类型">
          <el-select v-model="form.membership_type" placeholder="请选择">
            <el-option label="普通会员" value="普通会员" />
            <el-option label="VIP会员" value="VIP会员" />
            <el-option label="年卡会员" value="年卡会员" />
          </el-select>
        </el-form-item>
        <el-form-item label="加入日期">
          <el-date-picker
            v-model="form.join_date"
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
  name: 'Members',
  components: {
    Plus
  },
  setup() {
    const members = ref([])
    const loading = ref(false)
    const dialogVisible = ref(false)
    const dialogTitle = ref('添加会员')
    const form = ref({
      name: '',
      phone: '',
      email: '',
      gender: 'male',
      age: 25,
      membership_type: '普通会员',
      join_date: new Date().toISOString().split('T')[0]
    })
    const editingId = ref(null)

    const loadMembers = async () => {
      loading.value = true
      try {
        const { data, error } = await supabase
          .from('members')
          .select('*')
          .order('id', { ascending: false })

        if (error) throw error
        members.value = data || []
      } catch (error) {
        ElMessage.error('加载会员数据失败: ' + error.message)
      } finally {
        loading.value = false
      }
    }

    const handleAdd = () => {
      dialogTitle.value = '添加会员'
      editingId.value = null
      form.value = {
        name: '',
        phone: '',
        email: '',
        gender: 'male',
        age: 25,
        membership_type: '普通会员',
        join_date: new Date().toISOString().split('T')[0]
      }
      dialogVisible.value = true
    }

    const handleEdit = (row) => {
      dialogTitle.value = '编辑会员'
      editingId.value = row.id
      form.value = { ...row }
      dialogVisible.value = true
    }

    const handleDelete = async (row) => {
      try {
        await ElMessageBox.confirm('确定要删除该会员吗？', '提示', {
          type: 'warning'
        })

        const { error } = await supabase
          .from('members')
          .delete()
          .eq('id', row.id)

        if (error) throw error
        ElMessage.success('删除成功')
        loadMembers()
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
            .from('members')
            .update(form.value)
            .eq('id', editingId.value)

          if (error) throw error
          ElMessage.success('更新成功')
        } else {
          // 新增
          const { error } = await supabase
            .from('members')
            .insert([form.value])

          if (error) throw error
          ElMessage.success('添加成功')
        }
        dialogVisible.value = false
        loadMembers()
      } catch (error) {
        ElMessage.error('操作失败: ' + error.message)
      }
    }

    onMounted(() => {
      loadMembers()
    })

    return {
      members,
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
.members {
  max-width: 1400px;
  margin: 0 auto;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}
</style>

