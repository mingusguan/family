package com.youlai.boot.familyrecipe.enums;

/** 家庭食谱的可见范围。 */
public enum FamilyRecipeVisibilityEnum {
    PRIVATE("仅自己"),
    FAMILY("家庭成员");

    private final String label;

    FamilyRecipeVisibilityEnum(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
