package com.youlai.boot.framework.integration.sms.service.impl;

import cn.hutool.core.util.StrUtil;
import com.aliyun.dypnsapi20170525.Client;
import com.aliyun.dypnsapi20170525.models.CheckSmsVerifyCodeRequest;
import com.aliyun.dypnsapi20170525.models.CheckSmsVerifyCodeResponse;
import com.aliyun.dypnsapi20170525.models.SendSmsVerifyCodeRequest;
import com.aliyun.dypnsapi20170525.models.SendSmsVerifyCodeResponse;
import com.aliyun.teaopenapi.models.Config;
import com.youlai.boot.framework.integration.sms.config.FamilySmsProperties;
import com.youlai.boot.framework.integration.sms.service.AppSmsGateway;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

/** 阿里云号码认证短信实现，验证码由平台生成和核验。 */
@Slf4j
@Component
@RequiredArgsConstructor
public class AliyunAppSmsGateway implements AppSmsGateway {

    private final FamilySmsProperties properties;

    @Override
    public boolean isAvailable() {
        return StrUtil.isAllNotBlank(
                properties.getAccessKeyId(),
                properties.getAccessKeySecret(),
                properties.getSignName(),
                properties.getTemplateCode()
        );
    }

    @Override
    public void send(String phone, String challengeId) {
        try {
            SendSmsVerifyCodeRequest request = new SendSmsVerifyCodeRequest()
                    .setCountryCode("86")
                    .setPhoneNumber(phone)
                    .setSignName(properties.getSignName())
                    .setTemplateCode(properties.getTemplateCode())
                    .setTemplateParam("{\"code\":\"##code##\",\"min\":\"5\"}")
                    .setCodeLength(6L)
                    .setCodeType(1L)
                    .setValidTime(300L)
                    .setInterval(60L)
                    .setDuplicatePolicy(1L)
                    .setReturnVerifyCode(false)
                    .setOutId(challengeId);
            SendSmsVerifyCodeResponse response = client().sendSmsVerifyCode(request);
            if (response.getBody() == null || !Boolean.TRUE.equals(response.getBody().getSuccess())
                    || !"OK".equals(response.getBody().getCode())) {
                throw new IllegalStateException("短信发送未成功");
            }
        } catch (Exception exception) {
            log.warn("APP 登录短信发送失败，异常类型={}", exception.getClass().getSimpleName());
            throw new IllegalStateException("短信服务暂时不可用", exception);
        }
    }

    @Override
    public boolean verify(String phone, String code, String challengeId) {
        try {
            CheckSmsVerifyCodeRequest request = new CheckSmsVerifyCodeRequest()
                    .setCountryCode("86")
                    .setPhoneNumber(phone)
                    .setVerifyCode(code)
                    .setOutId(challengeId);
            CheckSmsVerifyCodeResponse response = client().checkSmsVerifyCode(request);
            if (response.getBody() == null || !Boolean.TRUE.equals(response.getBody().getSuccess())
                    || !"OK".equals(response.getBody().getCode())) {
                throw new IllegalStateException("短信核验未成功");
            }
            // 调用成功不代表验证码正确，必须读取模型中的 PASS 结果。
            return response.getBody().getModel() != null
                    && "PASS".equals(response.getBody().getModel().getVerifyResult());
        } catch (Exception exception) {
            log.warn("APP 登录短信核验失败，异常类型={}", exception.getClass().getSimpleName());
            throw new IllegalStateException("短信服务暂时不可用", exception);
        }
    }

    private Client client() throws Exception {
        Config config = new Config()
                .setAccessKeyId(properties.getAccessKeyId())
                .setAccessKeySecret(properties.getAccessKeySecret())
                .setEndpoint("dypnsapi.aliyuncs.com");
        return new Client(config);
    }
}
