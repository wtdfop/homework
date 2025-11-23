<template>
  <div id="app">
    <el-container>
      <el-header>
        <div class="header-content">
          <h1>🏋️ 健身管理系统</h1>
        </div>
      </el-header>
      <el-container>
        <el-aside width="200px">
          <el-menu
            :default-active="activeMenu"
            router
            class="sidebar-menu"
          >
            <el-menu-item index="/">
              <el-icon><HomeFilled /></el-icon>
              <span>首页</span>
            </el-menu-item>
            <el-menu-item index="/members">
              <el-icon><User /></el-icon>
              <span>会员管理</span>
            </el-menu-item>
            <el-menu-item index="/trainers">
              <el-icon><Avatar /></el-icon>
              <span>教练管理</span>
            </el-menu-item>
            <el-menu-item index="/sessions">
              <el-icon><Calendar /></el-icon>
              <span>训练课程</span>
            </el-menu-item>
          </el-menu>
        </el-aside>
        <el-main>
          <router-view />
        </el-main>
      </el-container>
    </el-container>
  </div>
</template>

<script>
import { ref, watch } from 'vue'
import { useRoute } from 'vue-router'
import { HomeFilled, User, Avatar, Calendar } from '@element-plus/icons-vue'

export default {
  name: 'App',
  components: {
    HomeFilled,
    User,
    Avatar,
    Calendar
  },
  setup() {
    const route = useRoute()
    const activeMenu = ref(route.path)

    watch(() => route.path, (newPath) => {
      activeMenu.value = newPath
    })

    return {
      activeMenu
    }
  }
}
</script>

<style>
* {
  margin: 0;
  padding: 0;
  box-sizing: border-box;
}

#app {
  font-family: 'Helvetica Neue', Helvetica, 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', Arial, sans-serif;
  height: 100vh;
}

.el-header {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  display: flex;
  align-items: center;
  padding: 0 20px;
}

.header-content h1 {
  margin: 0;
  font-size: 24px;
  font-weight: 600;
}

.el-aside {
  background-color: #304156;
  min-height: calc(100vh - 60px);
}

.sidebar-menu {
  border-right: none;
  background-color: #304156;
}

.sidebar-menu .el-menu-item {
  color: #bfcbd9;
}

.sidebar-menu .el-menu-item:hover {
  background-color: #263445;
  color: #409eff;
}

.sidebar-menu .el-menu-item.is-active {
  background-color: #409eff;
  color: white;
}

.el-main {
  background-color: #f0f2f5;
  padding: 20px;
}
</style>

