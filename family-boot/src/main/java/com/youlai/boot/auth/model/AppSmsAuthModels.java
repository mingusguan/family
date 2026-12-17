package com.youlai.boot.auth.model;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.Data;

/** APP 手机号验证码登录请求与响应模型。 */
public final class AppSmsAuthModels {

    private AppSmsAuthModels() {
    }

    /** 发送登录验证码请求。 */
    @Data
    public static class AppSmsCodeRequest {
        @NotBlank(message = "请输入手机号")
        @Pattern(regexp = "^1[3-9][0-9]{9}$", message = "请输入中国大陆 11 位手机号")
        private String phone;
    }

    /** 手机号验证码登录请求。 */
    @Data
    public static class AppSmsLoginRequest {
        @NotBlank(message = "请输入手机号")
        @Pattern(regexp = "^1[3-9][0-9]{9}$", message = "请输入中国大陆 11 位手机号")
        private String phone;

        @NotBlank(message = "请输入验证码")
        @Pattern(regexp = "^[0-9]{6}$", message = "请输入 6 位短信验证码")
        private String code;

        @NotBlank(message = "请先获取验证码")
        @Size(max = 64, message = "验证码标识不合法")
        private String challengeId;
    }

    /** 验证码发送结果。 */
    @Data
    public static class AppSmsChallengeVO {
        private String challengeId;
        private Integer expiresInSeconds;
    }
}
