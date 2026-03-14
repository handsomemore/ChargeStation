# 桩云管家 - 充电桩智慧运营平台 API 接口文档

> 本文档仅涵盖**本人负责模块**的接口：维修任务清单管理、可视化大屏数据、智能派单、Redis 缓存相关。

---

## 一、基础信息

| 项目 | 说明 |
|------|------|
| 基础地址 | `http://localhost:8080` |
| 数据格式 | JSON |
| 字符编码 | UTF-8 |

---

## 二、维修任务清单管理模块

### 2.1 分页查询维修任务列表（Redis 缓存）

**接口说明**：分页查询维修任务，结果使用 Redis 缓存，提升列表加载性能。

| 项目 | 说明 |
|------|------|
| 请求方式 | `GET` |
| 请求路径 | `/api/maintenance/tasks` |
| 缓存策略 | `taskList`，key: `page-size-status-faultLevel`，TTL 5 分钟 |

**请求参数**

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| page | Integer | 否 | 页码，默认 1 |
| size | Integer | 否 | 每页条数，默认 10 |
| status | String | 否 | 状态筛选：PENDING/DISPATCHED/PROCESSING/COMPLETED |
| faultLevel | Integer | 否 | 故障等级筛选：1-5 |

**请求示例**

```
GET /api/maintenance/tasks?page=1&size=10&status=PENDING
```

**响应示例**

```json
{
  "list": [
    {
      "id": 1,
      "taskNo": "MT2024001",
      "stationId": "S001",
      "stationName": "市中心充电站",
      "faultType": "充电故障",
      "faultLevel": 3,
      "faultDesc": "充电桩无法启动",
      "longitude": 116.397128,
      "latitude": 39.916527,
      "status": "PENDING",
      "assigneeId": null,
      "assigneeName": null,
      "createTime": "2024-01-15T10:00:00"
    }
  ],
  "total": 3,
  "pageNum": 1,
  "pageSize": 10
}
```

---

### 2.2 根据 ID 获取任务详情

| 项目 | 说明 |
|------|------|
| 请求方式 | `GET` |
| 请求路径 | `/api/maintenance/tasks/{id}` |

**路径参数**

| 参数名 | 类型 | 说明 |
|--------|------|------|
| id | Long | 任务 ID |

**响应示例**

```json
{
  "id": 1,
  "taskNo": "MT2024001",
  "stationId": "S001",
  "stationName": "市中心充电站",
  "faultType": "充电故障",
  "faultLevel": 3,
  "faultDesc": "充电桩无法启动",
  "longitude": 116.397128,
  "latitude": 39.916527,
  "status": "PENDING",
  "assigneeId": null,
  "assigneeName": null,
  "createTime": "2024-01-15T10:00:00"
}
```

---

### 2.3 新增维修任务

| 项目 | 说明 |
|------|------|
| 请求方式 | `POST` |
| 请求路径 | `/api/maintenance/tasks` |
| 缓存影响 | 新增后清除 `taskList` 缓存 |

**请求体**

```json
{
  "stationId": "S001",
  "stationName": "市中心充电站",
  "faultType": "充电故障",
  "faultLevel": 3,
  "faultDesc": "充电桩无法启动",
  "longitude": 116.397128,
  "latitude": 39.916527
}
```

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| stationId | String | 否 | 充电站 ID |
| stationName | String | 是 | 充电站名称 |
| faultType | String | 是 | 故障类型 |
| faultLevel | Integer | 否 | 故障等级 1-5，默认 1 |
| faultDesc | String | 否 | 故障描述 |
| longitude | Double | 否 | 经度 |
| latitude | Double | 否 | 纬度 |

**响应示例**

```json
{
  "id": 4,
  "taskNo": "MT1709876543210",
  "stationId": "S001",
  "stationName": "市中心充电站",
  "faultType": "充电故障",
  "faultLevel": 3,
  "faultDesc": "充电桩无法启动",
  "longitude": 116.397128,
  "latitude": 39.916527,
  "status": "PENDING",
  "assigneeId": null,
  "assigneeName": null,
  "createTime": "2024-01-15T14:30:00"
}
```

---

### 2.4 更新维修任务

| 项目 | 说明 |
|------|------|
| 请求方式 | `PUT` |
| 请求路径 | `/api/maintenance/tasks/{id}` |
| 缓存影响 | 更新后清除 `taskList` 缓存 |

**路径参数**

| 参数名 | 类型 | 说明 |
|--------|------|------|
| id | Long | 任务 ID |

**请求体**

```json
{
  "stationId": "S001",
  "stationName": "市中心充电站",
  "faultType": "充电故障",
  "faultLevel": 4,
  "faultDesc": "充电桩无法启动，需更换模块",
  "longitude": 116.397128,
  "latitude": 39.916527,
  "status": "PROCESSING"
}
```

---

### 2.5 删除维修任务

| 项目 | 说明 |
|------|------|
| 请求方式 | `DELETE` |
| 请求路径 | `/api/maintenance/tasks/{id}` |
| 缓存影响 | 删除后清除 `taskList` 缓存 |

**路径参数**

| 参数名 | 类型 | 说明 |
|--------|------|------|
| id | Long | 任务 ID |

---

### 2.6 刷新任务列表缓存

| 项目 | 说明 |
|------|------|
| 请求方式 | `POST` |
| 请求路径 | `/api/maintenance/tasks/cache/refresh` |
| 说明 | 手动清除维修任务列表 Redis 缓存，下次查询时重新加载 |

---

## 三、维修任务智能派单模块

### 3.1 智能派单推荐

**接口说明**：根据故障等级、时间衰减因子、GPS 距离、员工技能匹配，推荐最优维修人员。评分维度：

- **技能匹配分**（0-40 分）：员工技能与故障类型匹配度
- **距离分**（0-30 分）：员工与故障点 GPS 距离，越近越高
- **时间衰减分**（0-20 分）：任务创建时间越久，分数越高（越紧急）
- **故障等级分**（0-10 分）：故障等级越高，分数越高

| 项目 | 说明 |
|------|------|
| 请求方式 | `POST` |
| 请求路径 | `/api/maintenance/dispatch/smart/{taskId}` |
| 缓存策略 | `employeeLocations`，key: `taskId` |

**路径参数**

| 参数名 | 类型 | 说明 |
|--------|------|------|
| taskId | Long | 维修任务 ID |

**响应示例**

```json
[
  {
    "employeeId": 1,
    "employeeName": "张三",
    "skills": "充电故障,网络故障",
    "score": 78.5,
    "skillMatchScore": 40,
    "distanceScore": 25.2,
    "distanceKm": 2.4,
    "timeDecayScore": 10,
    "faultLevelScore": 9.99
  },
  {
    "employeeId": 2,
    "employeeName": "李四",
    "skills": "显示屏故障,充电故障",
    "score": 72.3,
    "skillMatchScore": 40,
    "distanceScore": 18.5,
    "distanceKm": 5.75,
    "timeDecayScore": 10,
    "faultLevelScore": 9.99
  }
]
```

---

### 3.2 执行派单

| 项目 | 说明 |
|------|------|
| 请求方式 | `POST` |
| 请求路径 | `/api/maintenance/dispatch/assign` |

**请求参数**

| 参数名 | 类型 | 必填 | 说明 |
|--------|------|------|------|
| taskId | Long | 是 | 任务 ID |
| employeeId | Long | 是 | 员工 ID |

**请求示例**

```
POST /api/maintenance/dispatch/assign?taskId=1&employeeId=1
```

---

## 四、可视化大屏数据接口

### 4.1 大屏概览统计

| 项目 | 说明 |
|------|------|
| 请求方式 | `GET` |
| 请求路径 | `/api/dashboard/overview` |

**响应示例**

```json
{
  "totalTasks": 15,
  "pendingTasks": 5,
  "processingTasks": 3,
  "completedTasks": 7,
  "idleEmployees": 8
}
```

| 字段 | 类型 | 说明 |
|------|------|------|
| totalTasks | Long | 任务总数 |
| pendingTasks | Long | 待派单任务数 |
| processingTasks | Long | 维修中任务数 |
| completedTasks | Long | 已完成任务数 |
| idleEmployees | Long | 空闲员工数 |

---

### 4.2 任务状态分布

| 项目 | 说明 |
|------|------|
| 请求方式 | `GET` |
| 请求路径 | `/api/dashboard/task-status-distribution` |

**响应示例**

```json
{
  "data": [
    { "name": "PENDING", "value": 5 },
    { "name": "DISPATCHED", "value": 2 },
    { "name": "PROCESSING", "value": 3 },
    { "name": "COMPLETED", "value": 7 }
  ]
}
```

---

### 4.3 故障等级分布

| 项目 | 说明 |
|------|------|
| 请求方式 | `GET` |
| 请求路径 | `/api/dashboard/fault-level-distribution` |

**响应示例**

```json
{
  "data": [
    { "level": 1, "count": 3 },
    { "level": 2, "count": 5 },
    { "level": 3, "count": 4 },
    { "level": 4, "count": 2 },
    { "level": 5, "count": 1 }
  ]
}
```

---

### 4.4 站点任务排行

| 项目 | 说明 |
|------|------|
| 请求方式 | `GET` |
| 请求路径 | `/api/dashboard/station-task-ranking` |
| 说明 | 按站点统计待处理（PENDING/PROCESSING）任务数，取前 10 |

**响应示例**

```json
{
  "data": [
    { "stationName": "市中心充电站", "taskCount": 5 },
    { "stationName": "科技园充电站", "taskCount": 3 },
    { "stationName": "高铁站充电站", "taskCount": 2 }
  ]
}
```

---

### 4.5 近 7 天任务趋势

| 项目 | 说明 |
|------|------|
| 请求方式 | `GET` |
| 请求路径 | `/api/dashboard/task-trend` |

**响应示例**

```json
{
  "data": [
    { "date": "2024-01-09", "count": 2 },
    { "date": "2024-01-10", "count": 5 },
    { "date": "2024-01-11", "count": 3 },
    { "date": "2024-01-12", "count": 4 },
    { "date": "2024-01-13", "count": 1 },
    { "date": "2024-01-14", "count": 0 },
    { "date": "2024-01-15", "count": 3 }
  ]
}
```

---

## 五、Redis 缓存说明

| 缓存名 | 用途 | Key 规则 | 说明 |
|--------|------|----------|------|
| taskList | 维修任务列表 | `page-size-status-faultLevel` | 分页列表缓存，增删改时清除 |
| employeeLocations | 智能派单推荐 | `taskId` | 按任务 ID 缓存推荐员工列表 |

**缓存清除时机**

- 任务新增、更新、删除：清除 `taskList` 全部
- 手动刷新：`POST /api/maintenance/tasks/cache/refresh`

---

## 六、状态枚举

### 任务状态（status）

| 值 | 说明 |
|----|------|
| PENDING | 待派单 |
| DISPATCHED | 已派单 |
| PROCESSING | 维修中 |
| COMPLETED | 已完成 |

### 故障等级（faultLevel）

| 值 | 说明 |
|----|------|
| 1 | 低 |
| 2 | 较低 |
| 3 | 中 |
| 4 | 较高 |
| 5 | 高 |

---

## 七、错误响应格式

```json
{
  "timestamp": "2024-01-15T14:30:00",
  "status": 400,
  "error": "Bad Request",
  "message": "参数校验失败",
  "path": "/api/maintenance/tasks"
}
```

---

*文档版本：1.0 | 更新日期：2024-01*
