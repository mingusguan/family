package com.youlai.boot.auth.service;

import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsChallengeVO;
import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsCodeRequest;
import com.youlai.boot.auth.model.AppSmsAuthModels.AppSmsLoginRequest;
import com.youlai.boot.framework.security.model.AuthenticationToken;

/** APP 手机号验证码登录和首次自动注册。 */
public interface AppSmsAuthService {

    AppSmsChallengeVO sendCode(AppSmsCodeRequest request);

    AuthenticationToken login(AppSmsLoginRequest request);
}
