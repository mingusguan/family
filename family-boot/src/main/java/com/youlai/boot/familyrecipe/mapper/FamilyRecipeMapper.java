package com.youlai.boot.familyrecipe.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.youlai.boot.familyrecipe.model.entity.FamilyRecipe;
import org.apache.ibatis.annotations.Mapper;

/** 家庭食谱数据访问入口。 */
@Mapper
public interface FamilyRecipeMapper extends BaseMapper<FamilyRecipe> {
}
