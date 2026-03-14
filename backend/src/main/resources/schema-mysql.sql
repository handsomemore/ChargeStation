-- MySQL 建库建表及初始数据（请在 MySQL 中执行此脚本）
CREATE DATABASE IF NOT EXISTS charging_pip DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE charging_pip;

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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 员工表
CREATE TABLE IF NOT EXISTS employee (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    skills VARCHAR(200),
    longitude DOUBLE,
    latitude DOUBLE,
    status VARCHAR(20) DEFAULT 'IDLE'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ========== 初始数据（幂等） ==========
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024001', 'S001', '市中心充电站', '充电故障', 3, '充电桩无法启动', 116.397128, 39.916527, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024001');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024002', 'S002', '科技园充电站', '显示屏故障', 2, '屏幕无显示', 116.310316, 39.961765, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024002');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024003', 'S003', '高铁站充电站', '网络故障', 1, '无法联网', 116.413554, 39.911013, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024003');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024004', 'S001', '市中心充电站', '网络故障', 2, '桩与平台断连', 116.398, 39.917, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024004');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024005', 'S004', '大学城充电站', '充电故障', 4, '快充模块过热保护', 116.285, 39.952, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024005');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024006', 'S002', '科技园充电站', '充电故障', 1, '插枪后无反应', 116.311, 39.962, 'DISPATCHED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024006');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024007', 'S005', '机场T2充电站', '显示屏故障', 3, '触摸屏失灵', 116.584, 40.078, 'PROCESSING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024007');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024008', 'S003', '高铁站充电站', '充电故障', 2, '充电中断', 116.414, 39.910, 'COMPLETED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024008');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024009', 'S001', '市中心充电站', '显示屏故障', 1, '亮度异常', 116.396, 39.916, 'COMPLETED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024009');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024010', 'S004', '大学城充电站', '网络故障', 3, '离线超过2小时', 116.286, 39.951, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024010');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024011', 'S006', '商场地下充电站', '充电故障', 5, '紧急：无法断电', 116.421, 39.898, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024011');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024012', 'S005', '机场T2充电站', '网络故障', 2, '扫码失败', 116.583, 40.077, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024012');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024013', 'S002', '科技园充电站', '显示屏故障', 2, '花屏', 116.309, 39.961, 'PROCESSING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024013');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024014', 'S006', '商场地下充电站', '充电故障', 3, '充电速度异常慢', 116.422, 39.899, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024014');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024015', 'S001', '市中心充电站', '充电故障', 2, '枪头卡住', 116.3975, 39.9162, 'COMPLETED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024015');

INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '张三', '充电故障,网络故障', 116.395, 39.915, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '张三' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '李四', '显示屏故障,充电故障', 116.308, 39.960, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '李四' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '王五', '网络故障,显示屏故障', 116.410, 39.908, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '王五' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '赵六', '充电故障,显示屏故障', 116.282, 39.950, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '赵六' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '钱七', '网络故障,充电故障', 116.418, 39.897, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '钱七' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '孙八', '充电故障', 116.578, 40.075, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '孙八' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '周九', '显示屏故障,网络故障', 116.312, 39.958, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '周九' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '吴十', '充电故障,网络故障,显示屏故障', 116.400, 39.920, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '吴十' LIMIT 1);

-- ========== 额外测试数据 ==========
-- 添加更多站点和任务数据
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024016', 'S007', '望京SOHO充电站', '充电故障', 3, '充电桩黑屏无反应', 116.478, 39.995, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024016');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024017', 'S008', '中关村软件园充电站', '网络故障', 2, '4G模块损坏', 116.315, 40.045, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024017');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024018', 'S009', '国贸CBD充电站', '显示屏故障', 4, '显示屏碎裂', 116.458, 39.909, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024018');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024019', 'S010', '三元桥充电站', '充电故障', 2, '充电枪锁死', 116.435, 39.968, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024019');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024020', 'S007', '望京SOHO充电站', '网络故障', 1, 'WiFi连接不稳定', 116.479, 39.994, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024020');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024021', 'S011', '通州万达充电站', '充电故障', 5, '紧急：电气火灾隐患', 116.656, 39.907, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024021');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024022', 'S008', '中关村软件园充电站', '显示屏故障', 3, '触摸无响应', 116.314, 40.046, 'DISPATCHED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024022');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024023', 'S012', '西单大悦城充电站', '充电故障', 2, '充电跳闸', 116.388, 39.914, 'PROCESSING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024023');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024024', 'S009', '国贸CBD充电站', '网络故障', 3, '支付系统离线', 116.459, 39.908, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024024');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024025', 'S010', '三元桥充电站', '显示屏故障', 1, '显示模糊', 116.436, 39.967, 'COMPLETED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024025');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024026', 'S013', '五道口购物中心充电站', '充电故障', 3, '充电桩异响', 116.317, 39.998, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024026');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024027', 'S011', '通州万达充电站', '网络故障', 2, '信号弱', 116.655, 39.906, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024027');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024028', 'S012', '西单大悦城充电站', '显示屏故障', 2, '白屏', 116.389, 39.915, 'DISPATCHED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024028');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024029', 'S014', '来福士广场充电站', '充电故障', 4, '快充模块故障', 116.427, 39.928, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024029');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024030', 'S013', '五道口购物中心充电站', '网络故障', 1, '网络延迟高', 116.318, 39.999, 'COMPLETED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024030');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024031', 'S015', '合生汇充电站', '充电故障', 3, '充电功率不足', 116.455, 39.888, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024031');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024032', 'S014', '来福士广场充电站', '显示屏故障', 2, '背光不亮', 116.428, 39.929, 'PROCESSING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024032');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024033', 'S016', '颐堤港充电站', '网络故障', 3, '服务器连接失败', 116.450, 40.012, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024033');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024034', 'S015', '合生汇充电站', '充电故障', 2, '充电桩死机', 116.456, 39.887, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024034');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024035', 'S017', '蓝色港湾充电站', '显示屏故障', 1, '色差严重', 116.510, 39.951, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024035');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024036', 'S016', '颐堤港充电站', '充电故障', 5, '紧急：高压保护跳闸', 116.451, 40.013, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024036');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024037', 'S018', '龙湖天街充电站', '网络故障', 2, '二维码扫描失败', 116.465, 39.878, 'DISPATCHED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024037');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024038', 'S017', '蓝色港湾充电站', '充电故障', 3, '充电接口损坏', 116.511, 39.950, 'PENDING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024038');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024039', 'S019', '大望路充电站', '显示屏故障', 2, '屏幕闪烁', 116.475, 39.914, 'PROCESSING'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024039');
INSERT INTO maintenance_task (task_no, station_id, station_name, fault_type, fault_level, fault_desc, longitude, latitude, status)
SELECT 'MT2024040', 'S018', '龙湖天街充电站', '充电故障', 1, '充电指示灯不亮', 116.466, 39.877, 'COMPLETED'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM maintenance_task WHERE task_no = 'MT2024040');

-- 添加更多员工数据
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '陈十一', '充电故障,显示屏故障', 116.480, 39.990, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '陈十一' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '林十二', '网络故障,充电故障', 116.320, 40.050, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '林十二' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '黄十三', '显示屏故障,网络故障', 116.460, 39.905, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '黄十三' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '杨十四', '充电故障,网络故障,显示屏故障', 116.438, 39.965, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '杨十四' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '赵十五', '充电故障', 116.655, 39.910, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '赵十五' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '周十六', '显示屏故障,网络故障', 116.390, 39.916, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '周十六' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '吴十七', '充电故障,网络故障', 116.430, 39.930, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '吴十七' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '郑十八', '显示屏故障,充电故障', 116.455, 39.885, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '郑十八' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '孙十九', '网络故障', 116.452, 40.015, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '孙十九' LIMIT 1);
INSERT INTO employee (name, skills, longitude, latitude, status)
SELECT '钱二十', '充电故障,显示屏故障,网络故障', 116.510, 39.955, 'IDLE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM employee WHERE name = '钱二十' LIMIT 1);

-- 更新部分员工状态为忙碌
UPDATE employee SET status = 'BUSY' WHERE name IN ('李四', '王五', '孙八');
