// 文件路径: entry/src/main/ets/utils/DBHelper.ets

import relationalStore from '@ohos.data.relationalStore';
import common from '@ohos.app.ability.common';
import { BusinessError } from '@ohos.base';

export class UserData {
  id: number = 0;
  username: string = '';
  password: string = ''; // 修复：加回密码字段
  role: string = '';
  loginType: string = '';
}

export class DBHelper {
  private rdbStore: relationalStore.RdbStore | null = null;
  private tableName: string = 'user_table';

  initDB(context: common.UIAbilityContext) {
    const STORE_CONFIG: relationalStore.StoreConfig = {
      name: 'ClassApp.db',
      securityLevel: relationalStore.SecurityLevel.S1
    };

    relationalStore.getRdbStore(context, STORE_CONFIG, (err: BusinessError, store: relationalStore.RdbStore) => {
      if (err) return;
      this.rdbStore = store;
      // 建表：确保包含 password 字段
      const sql = `CREATE TABLE IF NOT EXISTS ${this.tableName} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT,
        password TEXT,
        role TEXT,
        loginType TEXT
      )`;
      this.rdbStore.executeSql(sql);
    });
  }

  // 修复：统一方法名为 addUser，并支持存入密码
  addUser(user: UserData): Promise<void> {
    return new Promise((resolve) => {
      if (!this.rdbStore) return;

      const valueBucket: relationalStore.ValuesBucket = {
        'username': user.username,
        'password': user.password, // 存入密码
        'role': user.role,
        'loginType': user.loginType
      };

      this.rdbStore.insert(this.tableName, valueBucket, (err) => {
        if (!err) resolve();
      });
    });
  }

  // 功能：获取最后登录的一个用户（解决游客显示问题）
  getLastUser(): Promise<UserData> {
    return new Promise((resolve) => {
      if (!this.rdbStore) {
        resolve(new UserData());
        return;
      }

      let predicates = new relationalStore.RdbPredicates(this.tableName);
      predicates.orderByDesc('id');
      predicates.limitAs(1);

      this.rdbStore.query(predicates, ['username', 'role', 'loginType'], (err, resultSet) => {
        let user = new UserData();
        if (!err && resultSet.rowCount > 0) {
          resultSet.goToFirstRow();
          user.username = resultSet.getString(resultSet.getColumnIndex('username'));
          user.role = resultSet.getString(resultSet.getColumnIndex('role'));
          user.loginType = resultSet.getString(resultSet.getColumnIndex('loginType'));
        } else {
          user.username = '游客';
        }
        resultSet.close();
        resolve(user);
      });
    });
  }
}

export const dbHelper = new DBHelper();