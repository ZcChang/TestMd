import { Context } from '@kit.AbilityKit';
import { relationalStore } from '@kit.ArkData';
import { ExpenseDraft, ExpenseRecord } from './ExpenseRecord';

export interface ExpenseRepositoryPort {
  initialize(context: Context | undefined): Promise<void>;
  listRecent(): Promise<ExpenseRecord[]>;
  addExpense(draft: ExpenseDraft): Promise<ExpenseRecord>;
}

export class RdbExpenseRepository implements ExpenseRepositoryPort {
  private store: relationalStore.RdbStore | null = null;

  async initialize(context: Context | undefined): Promise<void> {
    if (this.store !== null) {
      return;
    }
    if (context === undefined) {
      throw new Error('Application context is unavailable');
    }
    const config: relationalStore.StoreConfig = {
      name: 'expense_ledger.db',
      securityLevel: relationalStore.SecurityLevel.S4,
      encrypt: true
    };
    const openedStore: relationalStore.RdbStore = await relationalStore.getRdbStore(context, config);
    await openedStore.executeSql('CREATE TABLE IF NOT EXISTS expenses (' +
      'id INTEGER PRIMARY KEY AUTOINCREMENT, item TEXT NOT NULL, amount REAL NOT NULL, ' +
      'category TEXT NOT NULL, record_date TEXT NOT NULL, raw_message TEXT NOT NULL)');
    this.store = openedStore;
  }

  async listRecent(): Promise<ExpenseRecord[]> {
    const store: relationalStore.RdbStore = this.requireStore();
    const predicates: relationalStore.RdbPredicates = new relationalStore.RdbPredicates('expenses');
    predicates.orderByDesc('id').limitAs(100);
    const resultSet: relationalStore.ResultSet = await store.query(predicates,
      ['id', 'item', 'amount', 'category', 'record_date', 'raw_message']);
    const records: ExpenseRecord[] = [];
    try {
      while (resultSet.goToNextRow()) {
        const draft: ExpenseDraft = new ExpenseDraft(
          resultSet.getString(1),
          resultSet.getDouble(2),
          resultSet.getString(3),
          resultSet.getString(4),
          resultSet.getString(5)
        );
        records.push(new ExpenseRecord(resultSet.getLong(0), draft));
      }
    } finally {
      resultSet.close();
    }
    records.reverse();
    return records;
  }

  async addExpense(draft: ExpenseDraft): Promise<ExpenseRecord> {
    const store: relationalStore.RdbStore = this.requireStore();
    const values: relationalStore.ValuesBucket = {
      item: draft.item,
      amount: draft.amount,
      category: draft.category,
      record_date: draft.date,
      raw_message: draft.rawMessage
    };
    const rowId: number = await store.insert('expenses', values);
    return new ExpenseRecord(rowId, draft);
  }

  private requireStore(): relationalStore.RdbStore {
    if (this.store === null) {
      throw new Error('Expense database is not initialized');
    }
    return this.store;
  }
}

export const expenseRepository: RdbExpenseRepository = new RdbExpenseRepository();
