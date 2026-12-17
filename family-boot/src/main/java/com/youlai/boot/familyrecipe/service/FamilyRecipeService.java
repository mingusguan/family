package com.youlai.boot.familyrecipe.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeDetailVO;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeQuery;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeSaveRequest;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeVO;

/** 家庭自己创建和分享的食谱服务。 */
public interface FamilyRecipeService {

    IPage<FamilyRecipeVO> getPage(FamilyRecipeQuery query);

    FamilyRecipeDetailVO getDetail(Long id);

    FamilyRecipeDetailVO create(FamilyRecipeSaveRequest request);

    FamilyRecipeDetailVO update(Long id, FamilyRecipeSaveRequest request);

    void delete(Long id);
}
