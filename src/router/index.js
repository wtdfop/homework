import { createRouter, createWebHistory } from 'vue-router'
import Home from '../views/Home.vue'
import Members from '../views/Members.vue'
import Trainers from '../views/Trainers.vue'
import Sessions from '../views/Sessions.vue'

const routes = [
  {
    path: '/',
    name: 'Home',
    component: Home
  },
  {
    path: '/members',
    name: 'Members',
    component: Members
  },
  {
    path: '/trainers',
    name: 'Trainers',
    component: Trainers
  },
  {
    path: '/sessions',
    name: 'Sessions',
    component: Sessions
  }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router

