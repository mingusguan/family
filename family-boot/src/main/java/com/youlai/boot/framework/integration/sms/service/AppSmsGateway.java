package com.youlai.boot.framework.integration.sms.service;

/** APP 手机号验证码的外部发送与核验入口。 */
public interface AppSmsGateway {

    boolean isAvailable();

    void send(String phone, String challengeId);

    boolean verify(String phone, String code, String challengeId);
}
