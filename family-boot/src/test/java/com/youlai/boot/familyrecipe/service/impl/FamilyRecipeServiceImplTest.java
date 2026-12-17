package com.youlai.boot.familyrecipe.service.impl;

import com.youlai.boot.common.exception.BusinessException;
import com.youlai.boot.family.service.FamilyService;
import com.youlai.boot.familyrecipe.enums.FamilyRecipeVisibilityEnum;
import com.youlai.boot.familyrecipe.enums.RecipeSourcePlatformEnum;
import com.youlai.boot.familyrecipe.mapper.FamilyRecipeMapper;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeIngredient;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeSaveRequest;
import com.youlai.boot.familyrecipe.model.entity.FamilyRecipe;
import com.youlai.boot.framework.security.util.SecurityUtils;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockedStatic;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mockStatic;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FamilyRecipeServiceImplTest {

    @Mock
    private FamilyRecipeMapper familyRecipeMapper;

    @Mock
    private FamilyService familyService;

    @InjectMocks
    private FamilyRecipeServiceImpl familyRecipeService;

    @Test
    void createShouldKeepSourceUrlAndDetectDouyinFromShareText() {
        FamilyRecipeSaveRequest request = new FamilyRecipeSaveRequest();
        request.setFamilyId(11L);
        request.setTitle(" 番茄炒蛋 ");
        request.setSummary("家里的做法");
        request.setSourceUrl("复制打开抖音看看 https://v.douyin.com/abc123/，记录一下");
        request.setVisibility(FamilyRecipeVisibilityEnum.FAMILY);
        FamilyRecipeIngredient ingredient = new FamilyRecipeIngredient();
        ingredient.setName("番茄");
        ingredient.setAmount("2个");
        request.setIngredients(List.of(ingredient));

        when(familyRecipeMapper.insert(any(FamilyRecipe.class))).thenAnswer(invocation -> {
            FamilyRecipe recipe = invocation.getArgument(0);
            recipe.setId(21L);
            return 1;
        });

        try (MockedStatic<SecurityUtils> securityUtils = mockStatic(SecurityUtils.class)) {
            securityUtils.when(SecurityUtils::getUserId).thenReturn(7L);
            var result = familyRecipeService.create(request);

            assertEquals(21L, result.getId());
            assertEquals("番茄炒蛋", result.getTitle());
            assertEquals(RecipeSourcePlatformEnum.DOUYIN, result.getSourcePlatform());
            assertEquals("https://v.douyin.com/abc123/", result.getSourceUrl());
            assertEquals(1, result.getIngredients().size());
        }

        ArgumentCaptor<FamilyRecipe> captor = ArgumentCaptor.forClass(FamilyRecipe.class);
        verify(familyRecipeMapper).insert(captor.capture());
        assertEquals(7L, captor.getValue().getCreatorId());
        assertEquals(11L, captor.getValue().getFamilyId());
    }

    @Test
    void updateShouldRejectAnotherFamilyMember() {
        FamilyRecipe recipe = FamilyRecipe.create(
                11L,
                9L,
                createRequest(),
                "[]",
                "[]"
        );
        recipe.setId(21L);
        when(familyRecipeMapper.selectById(21L)).thenReturn(recipe);

        try (MockedStatic<SecurityUtils> securityUtils = mockStatic(SecurityUtils.class)) {
            securityUtils.when(SecurityUtils::getUserId).thenReturn(7L);
            assertThrows(BusinessException.class, () -> familyRecipeService.update(21L, createRequest()));
        }

        verify(familyRecipeMapper, never()).updateById(any(FamilyRecipe.class));
    }

    private FamilyRecipeSaveRequest createRequest() {
        FamilyRecipeSaveRequest request = new FamilyRecipeSaveRequest();
        request.setFamilyId(11L);
        request.setTitle("清蒸鱼");
        return request;
    }
}
