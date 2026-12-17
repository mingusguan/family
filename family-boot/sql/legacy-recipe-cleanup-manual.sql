-- 用户决定彻底废弃旧平台同步食谱，不迁移数据。
-- 本脚本会永久删除旧食谱表，必须由用户手动执行；代理不得在生产环境执行。
-- 执行前先确认目标 schema，并完成可恢复备份。本脚本只覆盖食谱模块自己的表。

DROP TABLE IF EXISTS recipe_rule_hit;
DROP TABLE IF EXISTS recipe_cooked_record;
DROP TABLE IF EXISTS recipe_favorite;
DROP TABLE IF EXISTS baby_recipe_category;
DROP TABLE IF EXISTS baby_recipe;
DROP TABLE IF EXISTS baby_recipe_rule;
DROP TABLE IF EXISTS recipe_sync_task;
DROP TABLE IF EXISTS recipe_source;
