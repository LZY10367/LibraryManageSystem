-- --------------------------------------------
-- 1. 创建数据库
-- --------------------------------------------
DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE library_db;

-- --------------------------------------------
-- 2. 创建用户表
-- --------------------------------------------
CREATE TABLE `user` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) NOT NULL COMMENT '用户名/学号',
    `password` VARCHAR(100) NOT NULL COMMENT '密码',
    `real_name` VARCHAR(50) DEFAULT NULL COMMENT '真实姓名',
    `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
    `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    `avatar` VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
    `role` VARCHAR(20) NOT NULL DEFAULT 'user' COMMENT '角色：admin-管理员，user-普通用户',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态：0-禁用，1-正常',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    KEY `idx_role` (`role`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- --------------------------------------------
-- 3. 创建图书分类表
-- --------------------------------------------
CREATE TABLE `category` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '分类ID',
    `name` VARCHAR(50) NOT NULL COMMENT '分类名称',
    `sort` INT DEFAULT 0 COMMENT '排序号',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='图书分类表';

-- --------------------------------------------
-- 4. 创建图书表
-- --------------------------------------------
CREATE TABLE `book` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '图书ID',
    `book_name` VARCHAR(100) NOT NULL COMMENT '书名',
    `author` VARCHAR(50) DEFAULT NULL COMMENT '作者',
    `isbn` VARCHAR(20) DEFAULT NULL COMMENT 'ISBN号',
    `category_id` BIGINT DEFAULT NULL COMMENT '分类ID',
    `publisher` VARCHAR(100) DEFAULT NULL COMMENT '出版社',
    `publish_date` DATE DEFAULT NULL COMMENT '出版日期',
    `price` DECIMAL(10,2) DEFAULT NULL COMMENT '价格',
    `stock` INT NOT NULL DEFAULT 1 COMMENT '库存数量',
    `total` INT NOT NULL DEFAULT 1 COMMENT '总数量',
    `description` TEXT DEFAULT NULL COMMENT '图书简介',
    `cover_img` VARCHAR(255) DEFAULT NULL COMMENT '封面图片URL',
    `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态：0-下架，1-上架',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_book_name` (`book_name`),
    KEY `idx_category_id` (`category_id`),
    KEY `idx_isbn` (`isbn`),
    KEY `idx_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='图书表';

-- --------------------------------------------
-- 5. 创建借阅记录表
-- --------------------------------------------
CREATE TABLE `borrow_record` (
    `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '记录ID',
    `user_id` BIGINT NOT NULL COMMENT '用户ID',
    `book_id` BIGINT NOT NULL COMMENT '图书ID',
    `borrow_time` DATETIME DEFAULT NULL COMMENT '借阅时间（审核通过时间）',
    `due_time` DATETIME DEFAULT NULL COMMENT '应还时间',
    `return_time` DATETIME DEFAULT NULL COMMENT '实际归还时间',
    `renew_count` INT DEFAULT 0 COMMENT '续借次数',
    `status` VARCHAR(20) NOT NULL DEFAULT 'pending' COMMENT '状态：pending-待审核，borrowing-借阅中，returning-还书中，returned-已归还，rejected-已拒绝，overdue-已逾期',
    `remark` VARCHAR(255) DEFAULT NULL COMMENT '备注',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（申请时间）',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_user_id` (`user_id`),
    KEY `idx_book_id` (`book_id`),
    KEY `idx_status` (`status`),
    KEY `idx_due_time` (`due_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='借阅记录表';

-- ============================================
-- 插入测试数据
-- ============================================

-- --------------------------------------------
-- 用户数据
-- 密码统一为：123456（明文存储，教学简化）
-- --------------------------------------------
INSERT INTO `user` (`username`, `password`, `real_name`, `phone`, `email`, `role`, `status`) VALUES
('admin', '123456', '系统管理员', '13800000000', 'admin@library.com', 'admin', 1),
('2021001', '123456', '张三', '13811111111', 'zhangsan@stu.edu.cn', 'user', 1),
('2021002', '123456', '李四', '13822222222', 'lisi@stu.edu.cn', 'user', 1),
('2021003', '123456', '王五', '13833333333', 'wangwu@stu.edu.cn', 'user', 1),
('2021004', '123456', '赵六', '13844444444', 'zhaoliu@stu.edu.cn', 'user', 1),
('2021005', '123456', '钱七', '13855555555', 'qianqi@stu.edu.cn', 'user', 0);

-- --------------------------------------------
-- 图书分类数据
-- --------------------------------------------
INSERT INTO `category` (`name`, `sort`) VALUES
('计算机科学', 1),
('文学小说', 2),
('经济管理', 3),
('自然科学', 4),
('历史哲学', 5),
('艺术设计', 6),
('外语学习', 7),
('生活百科', 8);

-- --------------------------------------------
-- 图书数据
-- cover_img 使用占位图服务
-- --------------------------------------------
INSERT INTO `book` (`book_name`, `author`, `isbn`, `category_id`, `publisher`, `publish_date`, `price`, `stock`, `total`, `description`, `cover_img`, `status`) VALUES
-- 计算机科学类
('Java编程思想（第4版）', 'Bruce Eckel', '9787111213826', 1, '机械工业出版社', '2007-06-01', 108.00, 5, 5, 'Java领域的经典著作，全面深入地讲解Java语言的核心概念、语法、面向对象特性等，是学习Java的必读书籍。', 'https://picsum.photos/seed/java/200/280', 1),
('深入理解计算机系统（第3版）', 'Randal E.Bryant', '9787111544937', 1, '机械工业出版社', '2016-11-01', 139.00, 3, 3, '程序员必读经典，从程序员的角度理解计算机系统，涵盖数据表示、汇编语言、存储器层次结构、并发编程等。', 'https://picsum.photos/seed/csapp/200/280', 1),
('算法导论（第3版）', 'able', '9787111407010', 1, '机械工业出版社', '2013-01-01', 128.00, 4, 4, '算法领域的圣经，全面介绍算法设计与分析的方法，包含丰富的算法和数据结构。', 'https://picsum.photos/seed/algo/200/280', 1),
('Spring Boot实战', '克雷格·沃斯', '9787115417305', 1, '人民邮电出版社', '2016-09-01', 79.00, 6, 6, 'Spring Boot入门到精通的实战指南，帮助开发者快速构建企业级应用。', 'https://picsum.photos/seed/springboot/200/280', 1),
('Vue.js设计与实现', '霍春阳', '9787115583864', 1, '人民邮电出版社', '2022-01-01', 109.00, 4, 4, '深入剖析Vue.js 3.0的设计思路与实现细节，理解框架的核心原理。', 'https://picsum.photos/seed/vuejs/200/280', 1),
('数据库系统概论（第5版）', '王珊', '9787040406641', 1, '高等教育出版社', '2014-09-01', 49.00, 8, 8, '国内经典数据库教材，系统讲解数据库系统原理与应用。', 'https://picsum.photos/seed/database/200/280', 1),
('计算机网络（第7版）', '谢希仁', '9787121302954', 1, '电子工业出版社', '2017-01-01', 59.00, 5, 5, '国内广泛使用的计算机网络教材，内容全面、讲解清晰。', 'https://picsum.photos/seed/network/200/280', 1),

-- 文学小说类
('活着', '余华', '9787530212004', 2, '北京十月文艺出版社', '2012-08-01', 28.00, 10, 10, '余华代表作，讲述一个人历尽世间沧桑和磨难的一生，展现生命的韧性与坚强。', 'https://picsum.photos/seed/huozhe/200/280', 1),
('三体', '刘慈欣', '9787536692930', 2, '重庆出版社', '2008-01-01', 68.00, 8, 8, '中国科幻文学里程碑作品，雨果奖获奖作品，讲述地球文明与三体文明的宏大史诗。', 'https://picsum.photos/seed/santi/200/280', 1),
('百年孤独', '加西亚·马尔克斯', '9787544253994', 2, '南海出版公司', '2011-06-01', 55.00, 5, 5, '魔幻现实主义文学代表作，诺贝尔文学奖作品，讲述布恩迪亚家族七代人的传奇故事。', 'https://picsum.photos/seed/bainian/200/280', 1),
('围城', '钱钟书', '9787020024759', 2, '人民文学出版社', '1991-02-01', 39.00, 6, 6, '中国现代文学经典，以幽默讽刺的笔调描绘知识分子的婚姻与人生。', 'https://picsum.photos/seed/weicheng/200/280', 1),
('平凡的世界', '路遥', '9787530216781', 2, '北京十月文艺出版社', '2017-06-01', 108.00, 4, 4, '茅盾文学奖作品，展现中国城乡社会生活的巨大历史性变迁中普通人的奋斗与追求。', 'https://picsum.photos/seed/pingfan/200/280', 1),

-- 经济管理类
('经济学原理（第7版）', '曼昆', '9787301150894', 3, '北京大学出版社', '2015-05-01', 88.00, 6, 6, '全球最受欢迎的经济学入门教材，以通俗易懂的方式讲解经济学基本原理。', 'https://picsum.photos/seed/economics/200/280', 1),
('管理学（第13版）', '斯蒂芬·罗宾斯', '9787300234960', 3, '中国人民大学出版社', '2017-01-01', 75.00, 5, 5, '管理学领域的经典教材，系统介绍管理的基本理论与实践。', 'https://picsum.photos/seed/management/200/280', 1),

-- 自然科学类
('时间简史', '史蒂芬·霍金', '9787540460921', 4, '湖南科学技术出版社', '2014-06-01', 45.00, 4, 4, '探索宇宙奥秘的科普经典，用通俗的语言解释宇宙的起源、黑洞等深奥问题。', 'https://picsum.photos/seed/time/200/280', 1),
('物种起源', '达尔文', '9787544258609', 4, '南海出版公司', '2013-10-01', 68.00, 3, 3, '改变人类世界观的伟大著作，系统阐述了生物进化论。', 'https://picsum.photos/seed/origin/200/280', 1),

-- 历史哲学类
('人类简史', '尤瓦尔·赫拉利', '9787508647357', 5, '中信出版社', '2014-11-01', 68.00, 7, 7, '从认知革命、农业革命到科学革命，讲述人类如何从动物变成地球主宰。', 'https://picsum.photos/seed/sapiens/200/280', 1),
('苏菲的世界', '乔斯坦·贾德', '9787506394864', 5, '作家出版社', '2017-03-01', 58.00, 5, 5, '风靡全球的哲学启蒙书，以小说形式讲述西方哲学史。', 'https://picsum.photos/seed/sophie/200/280', 1),

-- 艺术设计类
('设计心理学', '唐纳德·诺曼', '9787508648330', 6, '中信出版社', '2015-06-01', 52.00, 4, 4, '设计领域必读经典，讲述以人为本的设计原则。', 'https://picsum.photos/seed/design/200/280', 1);

-- --------------------------------------------
-- 借阅记录数据
-- 模拟不同状态的借阅记录
-- --------------------------------------------

-- 张三的借阅记录
-- 记录1：已归还
INSERT INTO `borrow_record` (`user_id`, `book_id`, `borrow_time`, `due_time`, `return_time`, `renew_count`, `status`, `remark`, `create_time`) VALUES
(2, 1, '2024-10-01 10:00:00', '2024-10-31 10:00:00', '2024-10-25 14:30:00', 0, 'returned', '按时归还', '2024-09-30 09:00:00');

-- 记录2：借阅中
INSERT INTO `borrow_record` (`user_id`, `book_id`, `borrow_time`, `due_time`, `return_time`, `renew_count`, `status`, `remark`, `create_time`) VALUES
(2, 9, '2024-11-15 09:00:00', '2024-12-15 09:00:00', NULL, 0, 'borrowing', NULL, '2024-11-14 16:00:00');

-- 记录3：待审核
INSERT INTO `borrow_record` (`user_id`, `book_id`, `borrow_time`, `due_time`, `return_time`, `renew_count`, `status`, `remark`, `create_time`) VALUES
(2, 5, NULL, NULL, NULL, 0, 'pending', NULL, NOW());

-- 李四的借阅记录
-- 记录4：借阅中，已续借1次
INSERT INTO `borrow_record` (`user_id`, `book_id`, `borrow_time`, `due_time`, `return_time`, `renew_count`, `status`, `remark`, `create_time`) VALUES
(3, 8, '2024-11-01 11:00:00', '2024-12-31 11:00:00', NULL, 1, 'borrowing', '续借1次', '2024-10-31 10:00:00');

-- 记录5：还书中
INSERT INTO `borrow_record` (`user_id`, `book_id`, `borrow_time`, `due_time`, `return_time`, `renew_count`, `status`, `remark`, `create_time`) VALUES
(3, 13, '2024-11-10 14:00:00', '2024-12-10 14:00:00', NULL, 0, 'returning', NULL, '2024-11-09 09:00:00');

-- 王五的借阅记录
-- 记录6：已拒绝
INSERT INTO `borrow_record` (`user_id`, `book_id`, `borrow_time`, `due_time`, `return_time`, `renew_count`, `status`, `remark`, `create_time`) VALUES
(4, 3, NULL, NULL, NULL, 0, 'rejected', '库存不足', '2024-11-20 10:00:00');

-- 记录7：借阅中（即将到期）
INSERT INTO `borrow_record` (`user_id`, `book_id`, `borrow_time`, `due_time`, `return_time`, `renew_count`, `status`, `remark`, `create_time`) VALUES
(4, 17, '2024-11-20 15:00:00', DATE_ADD(NOW(), INTERVAL 3 DAY), NULL, 0, 'borrowing', '即将到期', '2024-11-19 11:00:00');

-- ============================================
-- 数据验证
-- ============================================
SELECT '========== 数据库初始化完成 ==========' AS message;
SELECT '' AS '';

SELECT '用户表数据：' AS 表名, COUNT(*) AS 记录数 FROM `user`
UNION ALL
SELECT '分类表数据：', COUNT(*) FROM `category`
UNION ALL
SELECT '图书表数据：', COUNT(*) FROM `book`
UNION ALL
SELECT '借阅记录数据：', COUNT(*) FROM `borrow_record`;

SELECT '' AS '';
SELECT '========== 测试账号 ==========' AS message;
SELECT username AS 用户名, real_name AS 姓名, role AS 角色, 
       CASE status WHEN 1 THEN '正常' ELSE '禁用' END AS 状态 
FROM `user`;

SELECT '' AS '';
SELECT '========== 借阅状态统计 ==========' AS message;
SELECT status AS 状态, COUNT(*) AS 数量 FROM `borrow_record` GROUP BY status;

SELECT '' AS '';
SELECT '初始化完成！管理员账号：admin，密码：123456' AS 提示;