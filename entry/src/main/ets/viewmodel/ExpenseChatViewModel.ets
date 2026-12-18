import { Context } from '@kit.AbilityKit';
import { ExpenseDraft, ExpenseRecord, ChatMessage } from '../model/ExpenseRecord';
import { ExpenseParser } from '../model/ExpenseParser';
import { ExpenseRepositoryPort, expenseRepository } from '../model/ExpenseRepository';

@ObservedV2
export class ExpenseChatViewModel {
  @Trace messages: ChatMessage[] = [];
  @Trace records: ExpenseRecord[] = [];
  @Trace totalToday: string = '0.00';
  @Trace isReady: boolean = false;
  @Trace isSending: boolean = false;
  private parser: ExpenseParser = new ExpenseParser();
  private repository: ExpenseRepositoryPort;
  private nextMessageId: number = 1;

  constructor(repository: ExpenseRepositoryPort = expenseRepository) {
    this.repository = repository;
  }

  async initialize(context: Context | undefined): Promise<void> {
    if (this.isReady) {
      return;
    }
    try {
      await this.repository.initialize(context);
      this.records = await this.repository.listRecent();
      if (this.records.length === 0) {
        this.messages.push(new ChatMessage(this.nextId(), false,
          '你好，我是你的记账助手。告诉我今天花了什么、多少钱，例如：“今天午饭吃了牛肉面，花了 28 元”。'));
      } else {
        this.messages.push(new ChatMessage(this.nextId(), false, '已从本地账本恢复最近记录，继续告诉我你的消费吧。'));
        for (let index: number = 0; index < this.records.length; index++) {
          const record: ExpenseRecord = this.records[index];
          this.messages.push(new ChatMessage(this.nextId(), true, record.rawMessage));
          this.messages.push(new ChatMessage(this.nextId(), false, this.formatConfirmation(record)));
        }
      }
      this.updateTodayTotal();
      this.isReady = true;
    } catch (_error) {
      this.messages.push(new ChatMessage(this.nextId(), false, '本地账本打开失败，请稍后重试。'));
    }
  }

  async sendMessage(message: string): Promise<void> {
    const normalizedMessage: string = message.trim();
    if (normalizedMessage.length === 0 || this.isSending || !this.isReady) {
      return;
    }
    this.messages.push(new ChatMessage(this.nextId(), true, normalizedMessage));
    const draft: ExpenseDraft | null = this.parser.parse(normalizedMessage);
    if (draft === null) {
      this.messages.push(new ChatMessage(this.nextId(), false,
        '我还没识别出金额。请试试“今天午饭吃了牛肉面，花了 28 元”这样的说法。'));
      return;
    }
    this.isSending = true;
    try {
      const record: ExpenseRecord = await this.repository.addExpense(draft);
      this.records.push(record);
      this.messages.push(new ChatMessage(this.nextId(), false, this.formatConfirmation(record)));
      this.updateTodayTotal();
    } catch (_error) {
      this.messages.push(new ChatMessage(this.nextId(), false, '保存到账本失败，请检查存储空间后重试。'));
    } finally {
      this.isSending = false;
    }
  }

  sendSample(message: string): Promise<void> {
    return this.sendMessage(message);
  }

  clearConversationCache(): void {
    this.messages = [];
  }

  private formatConfirmation(record: ExpenseRecord): string {
    return `已记下：${record.date} · ${record.item} · ${record.category} · ¥${record.amount.toFixed(2)}`;
  }

  private updateTodayTotal(): void {
    const currentDate: Date = new Date();
    const today: string = `${currentDate.getFullYear()}-${this.padNumber(currentDate.getMonth() + 1)}-${this.padNumber(currentDate.getDate())}`;
    let total: number = 0;
    for (let index: number = 0; index < this.records.length; index++) {
      if (this.records[index].date === today) {
        total += this.records[index].amount;
      }
    }
    this.totalToday = total.toFixed(2);
  }

  private nextId(): number {
    const currentId: number = this.nextMessageId;
    this.nextMessageId += 1;
    return currentId;
  }

  private padNumber(value: number): string {
    if (value < 10) {
      return `0${value}`;
    }
    return value.toString();
  }
}
