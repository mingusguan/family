package com.youlai.boot.framework.integration.sms.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/** APP 手机号验证码使用的阿里云号码认证短信配置。 */
@Data
@Component
@ConfigurationProperties(prefix = "family-auth.sms")
public class FamilySmsProperties {

    private String accessKeyId;
    private String accessKeySecret;
    private String signName;
    private String templateCode;
}
