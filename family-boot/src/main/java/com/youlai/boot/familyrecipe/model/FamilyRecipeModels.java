package com.youlai.boot.familyrecipe.model;

import com.youlai.boot.common.base.BaseQuery;
import com.youlai.boot.familyrecipe.enums.FamilyRecipeVisibilityEnum;
import com.youlai.boot.familyrecipe.enums.RecipeSourcePlatformEnum;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;
import java.util.List;

/** 家庭食谱请求和响应模型。 */
public final class FamilyRecipeModels {

    private FamilyRecipeModels() {
    }

    /** 家庭食谱分页查询。 */
    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class FamilyRecipeQuery extends BaseQuery {
        @NotNull(message = "家庭不能为空")
        private Long familyId;

        @Size(max = 100, message = "关键词不能超过100个字符")
        private String keyword;

        private FamilyRecipeVisibilityEnum visibility;
    }

    /** 家庭食谱创建或编辑参数。 */
    @Data
    public static class FamilyRecipeSaveRequest {
        @NotNull(message = "家庭不能为空")
        private Long familyId;

        @NotBlank(message = "食谱标题不能为空")
        @Size(max = 120, message = "食谱标题不能超过120个字符")
        private String title;

        @Size(max = 2000, message = "简介不能超过2000个字符")
        private String summary;

        @Size(max = 2048, message = "封面地址不能超过2048个字符")
        private String coverUrl;

        @Valid
        @Size(max = 100, message = "食材不能超过100项")
        private List<FamilyRecipeIngredient> ingredients;

        @Valid
        @Size(max = 100, message = "步骤不能超过100项")
        private List<FamilyRecipeStep> steps;

        private RecipeSourcePlatformEnum sourcePlatform;

        @Size(max = 2048, message = "来源链接不能超过2048个字符")
        private String sourceUrl;

        @Size(max = 120, message = "原作者不能超过120个字符")
        private String sourceAuthor;

        @Size(max = 2000, message = "个人备注不能超过2000个字符")
        private String personalNote;

        private FamilyRecipeVisibilityEnum visibility;
    }

    /** 食谱食材。 */
    @Data
    public static class FamilyRecipeIngredient {
        @NotBlank(message = "食材名称不能为空")
        @Size(max = 80, message = "食材名称不能超过80个字符")
        private String name;

        @Size(max = 80, message = "食材用量不能超过80个字符")
        private String amount;
    }

    /** 食谱步骤。 */
    @Data
    public static class FamilyRecipeStep {
        @NotBlank(message = "步骤内容不能为空")
        @Size(max = 1000, message = "单个步骤不能超过1000个字符")
        private String content;
    }

    /** 家庭食谱列表项。 */
    @Data
    public static class FamilyRecipeVO {
        private Long id;
        private Long familyId;
        private Long creatorId;
        private String title;
        private String summary;
        private String coverUrl;
        private RecipeSourcePlatformEnum sourcePlatform;
        private String sourcePlatformLabel;
        private String sourceUrl;
        private String sourceAuthor;
        private String personalNote;
        private FamilyRecipeVisibilityEnum visibility;
        private String visibilityLabel;
        private Boolean editable;
        private Integer version;
        private LocalDateTime updateTime;
    }

    /** 家庭食谱详情。 */
    @Data
    @EqualsAndHashCode(callSuper = true)
    public static class FamilyRecipeDetailVO extends FamilyRecipeVO {
        private List<FamilyRecipeIngredient> ingredients;
        private List<FamilyRecipeStep> steps;
    }
}
