# 桩云管家 - 充电桩智慧运营平台 Demo

> 本项目为**本人负责模块**的功能 Demo，包含：维修任务清单管理、可视化大屏数据接口、智能派单、Redis 缓存。

## 项目结构

```
chargingPip/
├── backend/          # Spring Boot 后端
├── frontend/         # Vue 3 前端
├── docs/             # API 接口文档
└── README.md
```

## 功能模块

| 模块 | 说明 |
|------|------|
| 维修任务清单管理 | 任务 CRUD、分页查询、Redis 缓存 |
| 可视化大屏数据 | 概览统计、状态分布、故障等级、站点排行、任务趋势 |
| 智能派单 | 基于故障等级、时间衰减、GPS 距离、技能匹配的推荐算法 |
| Redis 缓存 | 任务列表、人员位置数据缓存 |

## 快速启动

### 环境要求

- JDK 17+
- Node.js 18+
- Redis 6+（可选，无 Redis 时需配置使用内存缓存）
- Maven 3.8+

### 1. 启动 Redis（可选）

```bash
# Docker
docker run -d -p 6379:6379 redis:7-alpine

# 或使用本地 Redis 服务
redis-server
```

> 若未启动 Redis，需在 `application.yml` 中配置 `spring.data.redis.host` 或使用 `spring.autoconfigure.exclude` 排除 Redis 自动配置，并改用内存缓存。

### 2. 启动后端

```bash
cd backend
mvn spring-boot:run
```

后端默认运行在 `http://localhost:8080`

### 3. 启动前端

```bash
cd frontend
npm install
npm run dev
```

前端默认运行在 `http://localhost:5173`

## API 文档

详见 [docs/API接口文档.md](docs/API接口文档.md)

## 技术栈

**后端**
- Spring Boot 3.2
- MyBatis
- Spring Data Redis
- H2 内存数据库（开发）

**前端**
- Vue 3
- Element Plus
- Vue Router
- Axios
- Vite
