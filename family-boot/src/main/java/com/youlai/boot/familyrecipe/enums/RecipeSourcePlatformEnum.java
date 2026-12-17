package com.youlai.boot.familyrecipe.enums;

/** 家庭食谱的来源平台。 */
public enum RecipeSourcePlatformEnum {
    MANUAL("自己记录"),
    DOUYIN("抖音"),
    XIAOHONGSHU("小红书"),
    OTHER("其他来源");

    private final String label;

    RecipeSourcePlatformEnum(String label) {
        this.label = label;
    }

    public String getLabel() {
        return label;
    }
}
