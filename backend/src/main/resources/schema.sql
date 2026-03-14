-- 维修任务表
CREATE TABLE IF NOT EXISTS maintenance_task (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    task_no VARCHAR(50) NOT NULL UNIQUE,
    station_id VARCHAR(50),
    station_name VARCHAR(100),
    fault_type VARCHAR(50),
    fault_level INT DEFAULT 1,
    fault_desc VARCHAR(500),
    longitude DOUBLE,
    latitude DOUBLE,
    status VARCHAR(20) DEFAULT 'PENDING',
    assignee_id BIGINT,
    assignee_name VARCHAR(50),
    create_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    update_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 员工表
CREATE TABLE IF NOT EXISTS employee (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    skills VARCHAR(200),
    longitude DOUBLE,
    latitude DOUBLE,
    status VARCHAR(20) DEFAULT 'IDLE'
);

-- ========== 初始化测试数据（幂等：仅当不存在时插入） ==========

-- 维修任务：多站点、多故障类型、多状态，便于测试列表/大屏/智能派单
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024001', 'S001', '市中心充电站', '充电故障', 3, '充电桩无法启动', 116.397128, 39.916527, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024001');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024002', 'S002', '科技园充电站', '显示屏故障', 2, '屏幕无显示', 116.310316, 39.961765, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024002');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024003', 'S003', '高铁站充电站', '网络故障', 1, '无法联网', 116.413554, 39.911013, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024003');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024004', 'S001', '市中心充电站', '网络故障', 2, '桩与平台断连', 116.398, 39.917, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024004');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024005', 'S004', '大学城充电站', '充电故障', 4, '快充模块过热保护', 116.285, 39.952, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024005');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024006', 'S002', '科技园充电站', '充电故障', 1, '插枪后无反应', 116.311, 39.962, 'DISPATCHED'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024006');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024007', 'S005', '机场T2充电站', '显示屏故障', 3, '触摸屏失灵', 116.584, 40.078, 'PROCESSING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024007');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024008', 'S003', '高铁站充电站', '充电故障', 2, '充电中断', 116.414, 39.910, 'COMPLETED'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024008');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024009', 'S001', '市中心充电站', '显示屏故障', 1, '亮度异常', 116.396, 39.916, 'COMPLETED'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024009');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024010', 'S004', '大学城充电站', '网络故障', 3, '离线超过2小时', 116.286, 39.951, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024010');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024011', 'S006', '商场地下充电站', '充电故障', 5, '紧急：无法断电', 116.421, 39.898, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024011');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024012', 'S005', '机场T2充电站', '网络故障', 2, '扫码失败', 116.583, 40.077, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024012');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024013', 'S002', '科技园充电站', '显示屏故障', 2, '花屏', 116.309, 39.961, 'PROCESSING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024013');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024014', 'S006', '商场地下充电站', '充电故障', 3, '充电速度异常慢', 116.422, 39.899, 'PENDING'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024014');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024015', 'S001', '市中心充电站', '充电故障', 2, '枪头卡住', 116.3975, 39.9162, 'COMPLETED'
WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024015');

-- 员工：多技能、不同位置，便于智能派单匹配
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '张三', '充电故障,网络故障', 116.395, 39.915, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '张三' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '李四', '显示屏故障,充电故障', 116.308, 39.960, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '李四' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '王五', '网络故障,显示屏故障', 116.410, 39.908, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '王五' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '赵六', '充电故障,显示屏故障', 116.282, 39.950, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '赵六' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '钱七', '网络故障,充电故障', 116.418, 39.897, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '钱七' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '孙八', '充电故障', 116.578, 40.075, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '孙八' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '周九', '显示屏故障,网络故障', 116.312, 39.958, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '周九' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '吴十', '充电故障,网络故障,显示屏故障', 116.400, 39.920, 'IDLE'
WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '吴十' LIMIT 1);
