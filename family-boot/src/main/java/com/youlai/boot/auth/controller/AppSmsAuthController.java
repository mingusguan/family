package com.youlai.boot.auth.controller;

import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsChallengeVO;
import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsCodeRequest;
import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsLoginRequest;
import com.youlai.boot.auth.service.AppSmsAuthService;
import com.youlai.boot.common.annotation.RepeatSubmit;
import com.youlai.boot.common.result.Result;
import com.youlai.boot.framework.security.model.AuthenticationToken;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/** 原生 APP 的手机号验证码登录和首次自动注册接口。 */
@Tag(name = "APP手机号认证")
@RestController
@RequestMapping("/api/v1/auth/app/sms")
@RequiredArgsConstructor
public class AppSmsAuthController {

    private final AppSmsAuthService appSmsAuthService;

    @Operation(summary = "发送 APP 登录验证码")
    @PostMapping("/code")
    @RepeatSubmit
    public Result<AppSmsChallengeVO> sendCode(@Valid @RequestBody AppSmsCodeRequest request) {
        return Result.success(appSmsAuthService.sendCode(request));
    }

    @Operation(summary = "手机号验证码登录或首次注册")
    @PostMapping("/login")
    @RepeatSubmit
    public Result<AuthenticationToken> login(@Valid @RequestBody AppSmsLoginRequest request) {
        return Result.success(appSmsAuthService.login(request));
    }
}
