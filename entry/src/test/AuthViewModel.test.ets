import { describe, it, expect } from '@ohos/hypium';
import { Context } from '@kit.AbilityKit';
import { AuthOperationResult, AuthRepositoryPort } from '../main/ets/model/AuthRepository';
import { AuthViewModel } from '../main/ets/viewmodel/AuthViewModel';

class FakeAuthRepository implements AuthRepositoryPort {
  userName: string | null = null;
  savedIdentifier: string = '';
  savedEmail: string = '';
  savedPassword: string = '';

  async initialize(_context: Context | undefined): Promise<void> {}

  async getSignedInUser(): Promise<string | null> {
    return this.userName;
  }

  async register(username: string, email: string, password: string): Promise<AuthOperationResult> {
    const identifier: string = username.toLowerCase();
    if (this.savedIdentifier === identifier) {
      return { success: false, message: '该用户名已注册。', token: '', displayName: '', responseJson: '' };
    }
    this.savedIdentifier = identifier;
    this.savedEmail = email;
    this.savedPassword = password;
    this.userName = identifier;
    return {
      success: true,
      message: '注册成功',
      token: 'test-token',
      displayName: identifier,
      responseJson: '{"success":true,"token":"test-token"}'
    };
  }

  async login(identifier: string, password: string): Promise<AuthOperationResult> {
    if (identifier === this.savedIdentifier && password === this.savedPassword) {
      this.userName = identifier;
      return {
        success: true,
        message: '登录成功',
        token: 'test-token',
        displayName: identifier,
        responseJson: '{"success":true,"token":"test-token"}'
      };
    }
    return { success: false, message: '账号或密码不正确。', token: '', displayName: '', responseJson: '' };
  }

  async logout(): Promise<void> {
    this.userName = null;
  }
}

export default function authViewModelTest() {
  describe('AuthViewModel', () => {
    it('restores the saved sign-in session on startup', 0, async () => {
      const repository: FakeAuthRepository = new FakeAuthRepository();
      repository.userName = 'ledger-user';
      const viewModel: AuthViewModel = new AuthViewModel(repository);

      await viewModel.initialize(undefined);

      expect(viewModel.isChecking).assertFalse();
      expect(viewModel.isAuthenticated).assertTrue();
      expect(viewModel.displayName).assertEqual('ledger-user');
    });

    it('registers and signs in an account with required email', 0, async () => {
      const repository: FakeAuthRepository = new FakeAuthRepository();
      const viewModel: AuthViewModel = new AuthViewModel(repository);
      viewModel.isRegistering = true;
      viewModel.username = 'person';
      viewModel.email = 'person@example.com';
      viewModel.password = 'strong-pass-1';

      await viewModel.submit();

      expect(viewModel.isAuthenticated).assertTrue();
      expect(viewModel.displayName).assertEqual('person');
      expect(viewModel.password).assertEqual('');
      expect(repository.savedEmail).assertEqual('person@example.com');
    });

    it('requires email during registration', 0, async () => {
      const repository: FakeAuthRepository = new FakeAuthRepository();
      const viewModel: AuthViewModel = new AuthViewModel(repository);
      viewModel.isRegistering = true;
      viewModel.username = 'person';
      viewModel.password = 'strong-pass-1';

      await viewModel.submit();

      expect(viewModel.isAuthenticated).assertFalse();
      expect(viewModel.errorMessage).assertEqual('请填写用户名、邮箱和密码。');
      expect(repository.savedIdentifier).assertEqual('');
    });

    it('rejects invalid credentials without signing in', 0, async () => {
      const repository: FakeAuthRepository = new FakeAuthRepository();
      const viewModel: AuthViewModel = new AuthViewModel(repository);
      viewModel.identifier = 'person@example.com';
      viewModel.password = 'incorrect-password';

      await viewModel.submit();

      expect(viewModel.isAuthenticated).assertFalse();
      expect(viewModel.errorMessage).assertEqual('账号或密码不正确。');
    });
  });
}
