package com.youlai.boot.familyrecipe.model.entity;

import com.baomidou.mybatisplus.annotation.TableLogic;
import com.baomidou.mybatisplus.annotation.TableName;
import com.fasterxml.jackson.annotation.JsonIgnore;
import com.youlai.boot.common.base.BaseEntity;
import com.youlai.boot.familyrecipe.enums.FamilyRecipeVisibilityEnum;
import com.youlai.boot.familyrecipe.enums.RecipeSourcePlatformEnum;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeSaveRequest;
import lombok.Getter;
import lombok.Setter;

/** 家庭自己维护的食谱实体，与旧的平台同步食谱完全独立。 */
@Getter
@Setter
@TableName("app_family_recipe")
public class FamilyRecipe extends BaseEntity {

    private Long familyId;
    private Long creatorId;
    private String title;
    private String summary;
    private String coverUrl;
    private String ingredientsJson;
    private String stepsJson;
    private RecipeSourcePlatformEnum sourcePlatform;
    private String sourceUrl;
    private String sourceAuthor;
    private String personalNote;
    private FamilyRecipeVisibilityEnum visibility;
    private Integer version;

    @TableLogic
    private Integer isDeleted;

    /** 由当前用户在指定家庭创建一份自己的食谱。 */
    @JsonIgnore
    public static FamilyRecipe create(
            Long familyId,
            Long creatorId,
            FamilyRecipeSaveRequest request,
            String ingredientsJson,
            String stepsJson
    ) {
        FamilyRecipe recipe = new FamilyRecipe();
        recipe.familyId = familyId;
        recipe.creatorId = creatorId;
        recipe.isDeleted = 0;
        recipe.version = 1;
        recipe.applyEditableContent(request, ingredientsJson, stepsJson);
        return recipe;
    }

    /** 家庭共享食谱只允许作者修改，防止普通成员覆盖他人的整理结果。 */
    public void updateByOwner(
            Long currentUserId,
            FamilyRecipeSaveRequest request,
            String ingredientsJson,
            String stepsJson
    ) {
        if (!creatorId.equals(currentUserId)) {
            throw new IllegalArgumentException("只有食谱作者可以修改");
        }
        applyEditableContent(request, ingredientsJson, stepsJson);
        this.version = version == null ? 1 : version + 1;
    }

    /** 删除同样限定为作者，逻辑删除保留数据恢复能力。 */
    public void archiveByOwner(Long currentUserId) {
        if (!creatorId.equals(currentUserId)) {
            throw new IllegalArgumentException("只有食谱作者可以删除");
        }
        this.isDeleted = 1;
    }

    private void applyEditableContent(
            FamilyRecipeSaveRequest request,
            String ingredientsJson,
            String stepsJson
    ) {
        this.title = request.getTitle().trim();
        this.summary = request.getSummary();
        this.coverUrl = request.getCoverUrl();
        this.ingredientsJson = ingredientsJson;
        this.stepsJson = stepsJson;
        this.sourcePlatform = request.getSourcePlatform() == null
                ? RecipeSourcePlatformEnum.MANUAL : request.getSourcePlatform();
        this.sourceUrl = request.getSourceUrl();
        this.sourceAuthor = request.getSourceAuthor();
        this.personalNote = request.getPersonalNote();
        this.visibility = request.getVisibility() == null
                ? FamilyRecipeVisibilityEnum.FAMILY : request.getVisibility();
    }
}
