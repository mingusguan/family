-- 家庭食谱模块，待由具备生产 DDL 权限的人员手动执行。
-- 旧宝宝食谱表不在本脚本中处理，避免把新功能上线和旧数据清理绑成同一次操作。

CREATE TABLE IF NOT EXISTS app_family_recipe (
  id BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键',
  family_id BIGINT NOT NULL COMMENT '所属家庭',
  creator_id BIGINT NOT NULL COMMENT '创建人和内容作者',
  title VARCHAR(120) NOT NULL COMMENT '食谱标题',
  summary TEXT DEFAULT NULL COMMENT '用户整理的简介',
  cover_url VARCHAR(2048) DEFAULT NULL COMMENT '用户上传的封面地址',
  ingredients_json LONGTEXT DEFAULT NULL COMMENT '有序食材 JSON',
  steps_json LONGTEXT DEFAULT NULL COMMENT '有序步骤 JSON',
  source_platform VARCHAR(24) NOT NULL DEFAULT 'MANUAL' COMMENT '来源平台：MANUAL/DOUYIN/XIAOHONGSHU/OTHER',
  source_url VARCHAR(2048) DEFAULT NULL COMMENT '用户保存的原平台链接，不作为可播放直链',
  source_author VARCHAR(120) DEFAULT NULL COMMENT '原作者名称',
  personal_note TEXT DEFAULT NULL COMMENT '家庭成员自己的备注',
  visibility VARCHAR(16) NOT NULL DEFAULT 'FAMILY' COMMENT '可见范围：PRIVATE/FAMILY',
  version INT NOT NULL DEFAULT 1 COMMENT '内容版本',
  is_deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除标记',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_family_recipe_family_visibility (family_id, is_deleted, visibility, update_time),
  KEY idx_family_recipe_family_creator (family_id, creator_id, update_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='家庭成员自己创建和分享的食谱';
