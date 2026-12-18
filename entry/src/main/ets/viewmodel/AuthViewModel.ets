import { Context } from '@kit.AbilityKit';
import { AuthRepositoryPort, authRepository, AuthOperationResult } from '../model/AuthRepository';

@ObservedV2
export class AuthViewModel {
  @Trace username: string = '';
  @Trace email: string = '';
  @Trace identifier: string = '';
  @Trace password: string = '';
  @Trace errorMessage: string = '';
  @Trace successMessage: string = '';
  @Trace isChecking: boolean = true;
  @Trace isAuthenticated: boolean = false;
  @Trace isRegistering: boolean = false;
  @Trace isSubmitting: boolean = false;
  @Trace displayName: string = '';
  private repository: AuthRepositoryPort;

  constructor(repository: AuthRepositoryPort = authRepository) {
    this.repository = repository;
  }

  async initialize(context: Context | undefined): Promise<void> {
    try {
      await this.repository.initialize(context);
      const signedInUser: string | null = await this.repository.getSignedInUser();
      if (signedInUser !== null) {
        this.displayName = signedInUser;
        this.isAuthenticated = true;
      }
    } catch (_error) {
      this.errorMessage = '登录状态读取失败，请检查网络后重试。';
    } finally {
      this.isChecking = false;
    }
  }

  toggleMode(): void {
    this.isRegistering = !this.isRegistering;
    this.errorMessage = '';
    this.successMessage = '';
  }

  async submit(): Promise<void> {
    this.errorMessage = '';
    this.successMessage = '';
    const normalizedUsername: string = this.username.trim();
    const normalizedEmail: string = this.email.trim().toLowerCase();
    const normalizedIdentifier: string = this.identifier.trim();
    if (this.isRegistering) {
      if (normalizedUsername.length === 0 || normalizedEmail.length === 0 || this.password.length === 0) {
        this.errorMessage = '请填写用户名、邮箱和密码。';
        return;
      }
      if (!this.isValidEmail(normalizedEmail)) {
        this.errorMessage = '请输入有效的邮箱地址。';
        return;
      }
    } else if (normalizedIdentifier.length === 0 || this.password.length === 0) {
      this.errorMessage = '请填写用户名或邮箱以及密码。';
      return;
    }
    if (this.password.length < 8) {
      this.errorMessage = '密码至少需要 8 个字符。';
      return;
    }

    this.isSubmitting = true;
    try {
      const result: AuthOperationResult = this.isRegistering ?
        await this.repository.register(normalizedUsername, normalizedEmail, this.password) :
        await this.repository.login(normalizedIdentifier, this.password);
      if (!result.success) {
        this.errorMessage = result.message.length > 0 ? result.message :
          (this.isRegistering ? '注册失败，请检查填写内容。' : '用户名、邮箱或密码不正确。');
        return;
      }
      if (this.isRegistering && result.token.length === 0) {
        this.isRegistering = false;
        this.identifier = normalizedEmail;
        this.password = '';
        this.successMessage = result.message.length > 0 ? result.message : '注册成功，请登录。';
        return;
      }
      if (result.token.length === 0) {
        this.errorMessage = '服务器未返回登录令牌，请稍后重试。';
        return;
      }
      this.displayName = result.displayName.length > 0 ? result.displayName : normalizedIdentifier;
      this.isAuthenticated = true;
      this.password = '';
    } catch (_error) {
      this.errorMessage = '无法连接服务器，请检查网络后重试。';
    } finally {
      this.isSubmitting = false;
    }
  }

  async logout(): Promise<void> {
    try {
      await this.repository.logout();
      this.isAuthenticated = false;
      this.isRegistering = false;
      this.identifier = '';
      this.password = '';
      this.successMessage = '';
    } catch (_error) {
      this.errorMessage = '退出登录失败，请稍后重试。';
    }
  }

  private isValidEmail(email: string): boolean {
    const atIndex: number = email.indexOf('@');
    const dotIndex: number = email.lastIndexOf('.');
    return atIndex > 0 && dotIndex > atIndex + 1 && dotIndex < email.length - 1;
  }
}
