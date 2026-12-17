package com.youlai.boot.familyrecipe.service.impl;

import cn.hutool.core.util.StrUtil;
import cn.hutool.json.JSONUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.youlai.boot.common.exception.BusinessException;
import com.youlai.boot.family.service.FamilyService;
import com.youlai.boot.familyrecipe.enums.FamilyRecipeVisibilityEnum;
import com.youlai.boot.familyrecipe.enums.RecipeSourcePlatformEnum;
import com.youlai.boot.familyrecipe.mapper.FamilyRecipeMapper;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeDetailVO;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeIngredient;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeQuery;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeSaveRequest;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeStep;
import com.youlai.boot.familyrecipe.model.FamilyRecipeModels.FamilyRecipeVO;
import com.youlai.boot.familyrecipe.model.entity.FamilyRecipe;
import com.youlai.boot.familyrecipe.service.FamilyRecipeService;
import com.youlai.boot.framework.security.util.SecurityUtils;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.net.URI;
import java.net.URISyntaxException;
import java.util.List;
import java.util.Locale;
import java.util.Objects;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 家庭自己维护的食谱用例实现。 */
@Service
@RequiredArgsConstructor
public class FamilyRecipeServiceImpl implements FamilyRecipeService {

    private static final Pattern FIRST_URL = Pattern.compile("https?://[\\x21-\\x7E]+");
    private static final String TRAILING_URL_CHARACTERS = "，。！？；、）》】）)]}>,.";

    private final FamilyRecipeMapper familyRecipeMapper;
    private final FamilyService familyService;

    @Override
    public IPage<FamilyRecipeVO> getPage(FamilyRecipeQuery query) {
        Long userId = requireCurrentUserId();
        familyService.ensureCurrentUserMember(query.getFamilyId());

        LambdaQueryWrapper<FamilyRecipe> wrapper = new LambdaQueryWrapper<FamilyRecipe>()
                .eq(FamilyRecipe::getFamilyId, query.getFamilyId())
                .and(scope -> scope.eq(FamilyRecipe::getVisibility, FamilyRecipeVisibilityEnum.FAMILY)
                        .or()
                        .eq(FamilyRecipe::getCreatorId, userId));
        if (query.getVisibility() != null) {
            wrapper.eq(FamilyRecipe::getVisibility, query.getVisibility());
            if (query.getVisibility() == FamilyRecipeVisibilityEnum.PRIVATE) {
                wrapper.eq(FamilyRecipe::getCreatorId, userId);
            }
        }
        if (StrUtil.isNotBlank(query.getKeyword())) {
            String keyword = query.getKeyword().trim();
            wrapper.and(search -> search.like(FamilyRecipe::getTitle, keyword)
                    .or()
                    .like(FamilyRecipe::getSummary, keyword)
                    .or()
                    .like(FamilyRecipe::getPersonalNote, keyword));
        }
        wrapper.orderByDesc(FamilyRecipe::getUpdateTime).orderByDesc(FamilyRecipe::getId);

        Page<FamilyRecipe> entityPage = familyRecipeMapper.selectPage(
                new Page<>(query.getPageNum(), query.getPageSize()), wrapper);
        Page<FamilyRecipeVO> result = new Page<>(entityPage.getCurrent(), entityPage.getSize(), entityPage.getTotal());
        result.setRecords(entityPage.getRecords().stream()
                .map(recipe -> toVO(recipe, userId))
                .toList());
        return result;
    }

    @Override
    public FamilyRecipeDetailVO getDetail(Long id) {
        Long userId = requireCurrentUserId();
        FamilyRecipe recipe = requireVisibleRecipe(id, userId);
        return toDetailVO(recipe, userId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public FamilyRecipeDetailVO create(FamilyRecipeSaveRequest request) {
        Long userId = requireCurrentUserId();
        familyService.ensureCurrentUserMember(request.getFamilyId());
        normalizeSource(request);
        String ingredientsJson = JSONUtil.toJsonStr(
                request.getIngredients() == null ? List.of() : request.getIngredients());
        String stepsJson = JSONUtil.toJsonStr(request.getSteps() == null ? List.of() : request.getSteps());

        FamilyRecipe recipe = FamilyRecipe.create(
                request.getFamilyId(), userId, request, ingredientsJson, stepsJson);
        if (familyRecipeMapper.insert(recipe) != 1) {
            throw new BusinessException("创建家庭食谱失败");
        }
        return toDetailVO(recipe, userId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public FamilyRecipeDetailVO update(Long id, FamilyRecipeSaveRequest request) {
        Long userId = requireCurrentUserId();
        FamilyRecipe recipe = requireVisibleRecipe(id, userId);
        if (!Objects.equals(recipe.getFamilyId(), request.getFamilyId())) {
            throw new BusinessException("不能把食谱移动到其他家庭");
        }
        requireOwner(recipe, userId);
        normalizeSource(request);

        String ingredientsJson = JSONUtil.toJsonStr(
                request.getIngredients() == null ? List.of() : request.getIngredients());
        String stepsJson = JSONUtil.toJsonStr(
                request.getSteps() == null ? List.of() : request.getSteps());
        recipe.updateByOwner(userId, request, ingredientsJson, stepsJson);
        if (familyRecipeMapper.updateById(recipe) != 1) {
            throw new BusinessException("家庭食谱已被修改，请刷新后重试");
        }
        return toDetailVO(recipe, userId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long id) {
        Long userId = requireCurrentUserId();
        FamilyRecipe recipe = requireVisibleRecipe(id, userId);
        requireOwner(recipe, userId);
        recipe.archiveByOwner(userId);
        if (familyRecipeMapper.deleteById(recipe.getId()) != 1) {
            throw new BusinessException("删除家庭食谱失败");
        }
    }

    private FamilyRecipe requireVisibleRecipe(Long id, Long userId) {
        FamilyRecipe recipe = familyRecipeMapper.selectById(id);
        if (recipe == null) {
            throw new BusinessException("家庭食谱不存在或已删除");
        }
        familyService.ensureCurrentUserMember(recipe.getFamilyId());
        boolean isPrivate = recipe.getVisibility() == FamilyRecipeVisibilityEnum.PRIVATE;
        if (isPrivate && !Objects.equals(recipe.getCreatorId(), userId)) {
            throw new BusinessException("家庭食谱不存在或已删除");
        }
        return recipe;
    }

    private void requireOwner(FamilyRecipe recipe, Long userId) {
        if (!Objects.equals(recipe.getCreatorId(), userId)) {
            throw new BusinessException("只有食谱作者可以修改或删除");
        }
    }

    private void normalizeSource(FamilyRecipeSaveRequest request) {
        String sourceUrl = StrUtil.trimToNull(request.getSourceUrl());
        if (sourceUrl == null) {
            request.setSourceUrl(null);
            if (request.getSourcePlatform() == null) {
                request.setSourcePlatform(RecipeSourcePlatformEnum.MANUAL);
            }
            return;
        }
        Matcher matcher = FIRST_URL.matcher(sourceUrl);
        if (!matcher.find()) {
            throw new BusinessException("来源链接格式不正确");
        }
        sourceUrl = trimTrailingPunctuation(matcher.group());
        URI uri;
        try {
            uri = new URI(sourceUrl);
        } catch (URISyntaxException exception) {
            throw new BusinessException("来源链接格式不正确");
        }
        if (!"http".equalsIgnoreCase(uri.getScheme()) && !"https".equalsIgnoreCase(uri.getScheme())) {
            throw new BusinessException("来源链接只支持 HTTP 或 HTTPS");
        }
        request.setSourceUrl(sourceUrl);
        if (request.getSourcePlatform() == null || request.getSourcePlatform() == RecipeSourcePlatformEnum.MANUAL) {
            request.setSourcePlatform(detectPlatform(uri.getHost()));
        }
    }

    private String trimTrailingPunctuation(String url) {
        int end = url.length();
        while (end > 0 && TRAILING_URL_CHARACTERS.indexOf(url.charAt(end - 1)) >= 0) {
            end--;
        }
        return url.substring(0, end);
    }

    private RecipeSourcePlatformEnum detectPlatform(String host) {
        String normalizedHost = StrUtil.blankToDefault(host, "").toLowerCase(Locale.ROOT);
        if (normalizedHost.equals("douyin.com") || normalizedHost.endsWith(".douyin.com")) {
            return RecipeSourcePlatformEnum.DOUYIN;
        }
        if (normalizedHost.equals("xiaohongshu.com") || normalizedHost.endsWith(".xiaohongshu.com")
                || normalizedHost.equals("xhslink.com") || normalizedHost.endsWith(".xhslink.com")) {
            return RecipeSourcePlatformEnum.XIAOHONGSHU;
        }
        return RecipeSourcePlatformEnum.OTHER;
    }

    private FamilyRecipeDetailVO toDetailVO(FamilyRecipe recipe, Long userId) {
        FamilyRecipeDetailVO result = new FamilyRecipeDetailVO();
        applyCommonFields(result, recipe, userId);
        result.setIngredients(parseList(recipe.getIngredientsJson(), FamilyRecipeIngredient.class));
        result.setSteps(parseList(recipe.getStepsJson(), FamilyRecipeStep.class));
        return result;
    }

    private FamilyRecipeVO toVO(FamilyRecipe recipe, Long userId) {
        FamilyRecipeVO result = new FamilyRecipeVO();
        applyCommonFields(result, recipe, userId);
        return result;
    }

    private void applyCommonFields(FamilyRecipeVO target, FamilyRecipe recipe, Long userId) {
        target.setId(recipe.getId());
        target.setFamilyId(recipe.getFamilyId());
        target.setCreatorId(recipe.getCreatorId());
        target.setTitle(recipe.getTitle());
        target.setSummary(recipe.getSummary());
        target.setCoverUrl(recipe.getCoverUrl());
        target.setSourcePlatform(recipe.getSourcePlatform());
        target.setSourcePlatformLabel(recipe.getSourcePlatform() == null
                ? null : recipe.getSourcePlatform().getLabel());
        target.setSourceUrl(recipe.getSourceUrl());
        target.setSourceAuthor(recipe.getSourceAuthor());
        target.setPersonalNote(recipe.getPersonalNote());
        target.setVisibility(recipe.getVisibility());
        target.setVisibilityLabel(recipe.getVisibility() == null
                ? null : recipe.getVisibility().getLabel());
        target.setEditable(Objects.equals(recipe.getCreatorId(), userId));
        target.setVersion(recipe.getVersion());
        target.setUpdateTime(recipe.getUpdateTime());
    }

    private <T> List<T> parseList(String json, Class<T> itemType) {
        if (StrUtil.isBlank(json)) {
            return List.of();
        }
        return JSONUtil.toList(json, itemType);
    }

    private Long requireCurrentUserId() {
        Long userId = SecurityUtils.getUserId();
        if (userId == null) {
            throw new BusinessException("请先登录");
        }
        return userId;
    }
}
