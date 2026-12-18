import { describe, it, expect } from '@ohos/hypium';
import { Context } from '@kit.AbilityKit';
import { ExpenseDraft, ExpenseRecord } from '../main/ets/model/ExpenseRecord';
import { ExpenseRepositoryPort } from '../main/ets/model/ExpenseRepository';
import { ExpenseChatViewModel } from '../main/ets/viewmodel/ExpenseChatViewModel';

class FakeExpenseRepository implements ExpenseRepositoryPort {
  records: ExpenseRecord[] = [];
  initialized: boolean = false;

  async initialize(_context: Context | undefined): Promise<void> {
    this.initialized = true;
  }

  async listRecent(): Promise<ExpenseRecord[]> {
    return this.records;
  }

  async addExpense(draft: ExpenseDraft): Promise<ExpenseRecord> {
    const record: ExpenseRecord = new ExpenseRecord(this.records.length + 1, draft);
    this.records.push(record);
    return record;
  }
}

export default function expenseChatViewModelTest() {
  describe('ExpenseChatViewModel', () => {
    it('persists a parsed expense and updates the daily total', 0, async () => {
      const repository: FakeExpenseRepository = new FakeExpenseRepository();
      const viewModel: ExpenseChatViewModel = new ExpenseChatViewModel(repository);
      await viewModel.initialize(undefined);

      await viewModel.sendMessage('今天午饭吃了牛肉面，花了 28 元');

      expect(repository.initialized).assertTrue();
      expect(repository.records.length).assertEqual(1);
      expect(repository.records[0].item).assertEqual('牛肉面');
      expect(repository.records[0].amount).assertEqual(28);
      expect(repository.records[0].category).assertEqual('餐饮');
      expect(viewModel.totalToday).assertEqual('28.00');
    });

    it('does not save a message when the amount cannot be extracted', 0, async () => {
      const repository: FakeExpenseRepository = new FakeExpenseRepository();
      const viewModel: ExpenseChatViewModel = new ExpenseChatViewModel(repository);
      await viewModel.initialize(undefined);

      await viewModel.sendMessage('今天吃了牛肉面');

      expect(repository.records.length).assertEqual(0);
      expect(viewModel.messages[2].text).assertContain('还没识别出金额');
    });

    it('clears chat presentation without deleting expense records', 0, async () => {
      const repository: FakeExpenseRepository = new FakeExpenseRepository();
      const viewModel: ExpenseChatViewModel = new ExpenseChatViewModel(repository);
      await viewModel.initialize(undefined);
      await viewModel.sendMessage('今天午饭吃了牛肉面，花了 28 元');

      viewModel.clearConversationCache();

      expect(repository.records.length).assertEqual(1);
      expect(viewModel.totalToday).assertEqual('28.00');
      expect(viewModel.messages.length).assertEqual(0);
    });
  });
}
