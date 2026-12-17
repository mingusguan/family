package com.youlai.boot.auth.service.impl;

import cn.hutool.core.util.IdUtil;
import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsChallengeVO;
import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsCodeRequest;
import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsLoginRequest;
import com.youlai.boot.auth.service.AppAuthService;
import com.youlai.boot.auth.service.AppSmsAuthService;
import com.youlai.boot.common.exception.BusinessException;
import com.youlai.boot.framework.integration.sms.service.AppSmsGateway;
import com.youlai.boot.framework.security.model.AuthenticationToken;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.Objects;

/** APP 手机号验证码登录与首次自动注册实现。 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AppSmsAuthServiceImpl implements AppSmsAuthService {

    private static final int CODE_EXPIRES_SECONDS = 300;
    private static final Duration SEND_INTERVAL = Duration.ofSeconds(60);
    private static final String CHALLENGE_KEY = "family:auth:sms:challenge:";
    private static final String INTERVAL_KEY = "family:auth:sms:interval:";

    private final AppSmsGateway smsGateway;
    private final AppAuthService appAuthService;
    private final RedisTemplate<String, Object> redisTemplate;

    @Override
    public AppSmsChallengeVO sendCode(AppSmsCodeRequest request) {
        if (!smsGateway.isAvailable()) {
            throw new BusinessException("短信认证服务尚未配置");
        }
        String phone = request.getPhone().trim();
        String intervalKey = INTERVAL_KEY + phone;
        Boolean acquired = redisTemplate.opsForValue().setIfAbsent(intervalKey, "1", SEND_INTERVAL);
        if (!Boolean.TRUE.equals(acquired)) {
            throw new BusinessException("验证码发送过于频繁，请稍后再试");
        }

        String challengeId = IdUtil.fastSimpleUUID();
        long expiresAt = System.currentTimeMillis() + CODE_EXPIRES_SECONDS * 1000L;
        try {
            smsGateway.send(phone, challengeId);
        } catch (RuntimeException exception) {
            redisTemplate.delete(intervalKey);
            log.warn("APP 登录短信发送失败，手机号尾号={}", phone.substring(phone.length() - 4));
            throw new BusinessException("短信暂时发送失败，请稍后重试");
        }
        redisTemplate.opsForValue().set(
                CHALLENGE_KEY + challengeId,
                phone + "|" + expiresAt,
                Duration.ofSeconds(CODE_EXPIRES_SECONDS)
        );

        AppSmsChallengeVO result = new AppSmsChallengeVO();
        result.setChallengeId(challengeId);
        result.setExpiresInSeconds(CODE_EXPIRES_SECONDS);
        return result;
    }

    @Override
    public AuthenticationToken login(AppSmsLoginRequest request) {
        String phone = request.getPhone().trim();
        String challengeKey = CHALLENGE_KEY + request.getChallengeId();
        Object stored = redisTemplate.opsForValue().get(challengeKey);
        if (!(stored instanceof String challenge) || !isChallengeValid(challenge, phone)) {
            throw new BusinessException("验证码已失效，请重新获取");
        }

        boolean verified;
        try {
            verified = smsGateway.verify(phone, request.getCode(), request.getChallengeId());
        } catch (RuntimeException exception) {
            throw new BusinessException("短信核验暂时不可用，请稍后重试");
        }
        if (!verified) {
            throw new BusinessException("验证码不正确，请重新输入");
        }

        // 并发登录时只有拿到并删除挑战值的请求可以继续，保证验证码一次性使用。
        Object consumed = redisTemplate.opsForValue().getAndDelete(challengeKey);
        if (!(consumed instanceof String consumedChallenge) || !isChallengeValid(consumedChallenge, phone)) {
            throw new BusinessException("验证码已失效，请重新获取");
        }
        return appAuthService.loginByVerifiedMobile(phone);
    }

    private boolean isChallengeValid(String challenge, String phone) {
        int separator = challenge.lastIndexOf('|');
        if (separator <= 0) {
            return false;
        }
        return Objects.equals(challenge.substring(0, separator), phone)
                && Long.parseLong(challenge.substring(separator + 1)) > System.currentTimeMillis();
    }
}
