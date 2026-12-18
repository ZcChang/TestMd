import { Context } from '@kit.AbilityKit';
import { http } from '@kit.NetworkKit';
import { relationalStore } from '@kit.ArkData';

const API_BASE_URL: string = 'http://47.94.167.46:8080/api/auth';

export interface AuthOperationResult {
  success: boolean;
  message: string;
  token: string;
  displayName: string;
  responseJson: string;
}

export interface AuthRepositoryPort {
  initialize(context: Context | undefined): Promise<void>;
  getSignedInUser(): Promise<string | null>;
  register(username: string, email: string, password: string): Promise<AuthOperationResult>;
  login(identifier: string, password: string): Promise<AuthOperationResult>;
  logout(): Promise<void>;
}

interface ApiResponse {
  success: boolean;
  message: string;
  token?: string;
  responseJson: string;
}

interface ServerAuthResponse {
  success: boolean;
  message: string;
  token?: string;
}

interface RegisterRequest {
  username: string;
  email: string;
  password: string;
}

interface LoginRequest {
  usernameOrEmail: string;
  password: string;
}

export class HttpAuthRepository implements AuthRepositoryPort {
  private store: relationalStore.RdbStore | null = null;

  async initialize(context: Context | undefined): Promise<void> {
    if (this.store !== null) {
      return;
    }
    if (context === undefined) {
      throw new Error('Application context is unavailable');
    }
    const config: relationalStore.StoreConfig = {
      name: 'local_auth.db',
      securityLevel: relationalStore.SecurityLevel.S4,
      encrypt: true
    };
    this.store = await relationalStore.getRdbStore(context, config);
    await this.store.executeSql('CREATE TABLE IF NOT EXISTS remote_auth_session (' +
      'id INTEGER PRIMARY KEY CHECK (id = 1), username TEXT NOT NULL, email TEXT NOT NULL, token TEXT NOT NULL)');
    await this.store.executeSql('CREATE TABLE IF NOT EXISTS remote_auth_payload (' +
      'id INTEGER PRIMARY KEY CHECK (id = 1), response_json TEXT NOT NULL)');
  }

  async getSignedInUser(): Promise<string | null> {
    const resultSet: relationalStore.ResultSet = await this.requireStore().querySql(
      'SELECT username, token FROM remote_auth_session WHERE id = 1');
    try {
      if (!resultSet.goToNextRow() || resultSet.getString(1).length === 0) {
        return null;
      }
      return resultSet.getString(0);
    } finally {
      resultSet.close();
    }
  }

  async register(username: string, email: string, password: string): Promise<AuthOperationResult> {
    const request: RegisterRequest = {
      username: username,
      email: email,
      password: password
    };
    const response: ApiResponse = await this.post('/register', request);
    if (response.success && response.token !== undefined && response.token.length > 0) {
      await this.saveSession(username, email, response.token, response.responseJson);
    }
    return {
      success: response.success,
      message: response.message,
      token: response.token ?? '',
      displayName: username,
      responseJson: response.responseJson
    };
  }

  async login(identifier: string, password: string): Promise<AuthOperationResult> {
    const request: LoginRequest = {
      usernameOrEmail: identifier,
      password: password
    };
    const response: ApiResponse = await this.post('/login', request);
    const token: string = response.token ?? '';
    if (response.success && token.length > 0) {
      await this.saveSession(identifier, identifier, token, response.responseJson);
    }
    return {
      success: response.success,
      message: response.message,
      token: token,
      displayName: identifier,
      responseJson: response.responseJson
    };
  }

  async logout(): Promise<void> {
    await this.requireStore().executeSql('DELETE FROM remote_auth_session WHERE id = 1');
    await this.requireStore().executeSql('DELETE FROM remote_auth_payload WHERE id = 1');
  }

  private async post(path: string, body: RegisterRequest | LoginRequest): Promise<ApiResponse> {
    const request: http.HttpRequest = http.createHttp();
    try {
      const response: http.HttpResponse = await request.request(`${API_BASE_URL}${path}`, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: JSON.stringify(body),
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 15000,
        readTimeout: 15000
      });
      if (typeof response.result !== 'string') {
        throw new Error('服务器返回了无法识别的数据。');
      }
      const serverResponse: ServerAuthResponse = JSON.parse(response.result) as ServerAuthResponse;
      if (response.responseCode < 200 || response.responseCode >= 300) {
        return {
          success: false,
          message: serverResponse.message || `请求失败（${response.responseCode}）。`,
          responseJson: response.result
        };
      }
      return {
        success: serverResponse.success,
        message: serverResponse.message,
        token: serverResponse.token,
        responseJson: response.result
      };
    } finally {
      request.destroy();
    }
  }

  private async saveSession(username: string, email: string, token: string, responseJson: string): Promise<void> {
    const store: relationalStore.RdbStore = this.requireStore();
    await store.executeSql('DELETE FROM remote_auth_session WHERE id = 1');
    await store.executeSql('DELETE FROM remote_auth_payload WHERE id = 1');
    const session: relationalStore.ValuesBucket = {
      id: 1,
      username: username,
      email: email,
      token: token
    };
    await store.insert('remote_auth_session', session);
    const payload: relationalStore.ValuesBucket = {
      id: 1,
      response_json: responseJson
    };
    await store.insert('remote_auth_payload', payload);
  }

  private requireStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('Authentication storage is not initialized');
    }
    return this.store;
  }
}

export const authRepository: AuthRepositoryPort = new HttpAuthRepository();
