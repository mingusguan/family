package com.youlai.boot.familyrecipe.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.youlai.boot.common.annotation.RepeatSubmit;
import com.youlai.boot.common.result.PageResult;
import com.youlai.boot.common.result.Result;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeDetailVO;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeQuery;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeSaveRequest;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeVO;
import com.youlai.boot.familyrecipe.service.FamilyRecipeService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** 原生鸿蒙客户端使用的家庭食谱接口。 */
@Tag(name = "APP家庭食谱")
@RestController
@RequestMapping("/api/v1/app/family-recipes")
@PreAuthorize("isAuthenticated()")
@RequiredArgsConstructor
public class FamilyRecipeAppController {

    private final FamilyRecipeService familyRecipeService;

    @Operation(summary = "家庭食谱分页")
    @GetMapping
    public PageResult<FamilyRecipeVO> getPage(@Valid FamilyRecipeQuery query) {
        IPage<FamilyRecipeVO> page = familyRecipeService.getPage(query);
        return PageResult.success(page);
    }

    @Operation(summary = "家庭食谱详情")
    @GetMapping("/{id}")
    public Result<FamilyRecipeDetailVO> getDetail(@PathVariable Long id) {
        return Result.success(familyRecipeService.getDetail(id));
    }

    @Operation(summary = "创建家庭食谱")
    @PostMapping
    @RepeatSubmit
    public Result<FamilyRecipeDetailVO> create(@Valid @RequestBody FamilyRecipeSaveRequest request) {
        return Result.success(familyRecipeService.create(request));
    }

    @Operation(summary = "编辑自己创建的家庭食谱")
    @PutMapping("/{id}")
    @RepeatSubmit
    public Result<FamilyRecipeDetailVO> update(
            @PathVariable Long id,
            @Valid @RequestBody FamilyRecipeSaveRequest request
    ) {
        return Result.success(familyRecipeService.update(id, request));
    }

    @Operation(summary = "删除自己创建的家庭食谱")
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        familyRecipeService.delete(id);
        return Result.success();
    }
}
