import { ExpenseDraft } from './ExpenseRecord';

export class ExpenseParser {
  parse(message: string, now: Date = new Date()): ExpenseDraft | null {
    const normalizedMessage: string = message.trim();
    const amountPattern: RegExp = /([0-9]+(?:\.[0-9]{1,2})?)\s*(?:人民币|元|块钱|块)/;
    const verbAmountPattern: RegExp = /(?:花了|花费|消费|支付|付了|用了)\s*([0-9]+(?:\.[0-9]{1,2})?)/;
    const symbolAmountPattern: RegExp = /[¥￥]\s*([0-9]+(?:\.[0-9]{1,2})?)/;
    let amountMatch: RegExpMatchArray | null = normalizedMessage.match(amountPattern);
    if (amountMatch === null) {
      amountMatch = normalizedMessage.match(verbAmountPattern);
    }
    if (amountMatch === null) {
      amountMatch = normalizedMessage.match(symbolAmountPattern);
    }
    if (amountMatch === null) {
      return null;
    }

    const amount: number = Number(amountMatch[1]);
    if (!Number.isFinite(amount) || amount <= 0 || amount > 100000000) {
      return null;
    }

    const date: string = this.resolveDate(normalizedMessage, now);
    const item: string = this.extractItem(normalizedMessage, amountPattern, verbAmountPattern, symbolAmountPattern);
    const category: string = this.resolveCategory(normalizedMessage);
    return new ExpenseDraft(item, amount, category, date, normalizedMessage);
  }

  private resolveDate(message: string, now: Date): string {
    const recordDate: Date = new Date(now.getTime());
    if (message.includes('昨天')) {
      recordDate.setDate(recordDate.getDate() - 1);
    }
    const year: string = recordDate.getFullYear().toString();
    const month: string = this.padNumber(recordDate.getMonth() + 1);
    const day: string = this.padNumber(recordDate.getDate());
    return `${year}-${month}-${day}`;
  }

  private extractItem(message: string, amountPattern: RegExp, verbAmountPattern: RegExp,
    symbolAmountPattern: RegExp): string {
    let item: string = message.replace(amountPattern, ' ');
    item = item.replace(verbAmountPattern, ' ');
    item = item.replace(symbolAmountPattern, ' ');
    item = item.replace(/(?:今天|昨天|刚才|早上|上午|中午|下午|晚上|早餐|午餐|晚餐|夜宵)/g, ' ');
    item = item.replace(/(?:花了|花费|消费|支付|付了|用了|吃了|吃|喝了|喝|买了|购买了|购买|一共|总共)/g, ' ');
    item = item.replace(/[，,。.!！?？\s]+/g, ' ').trim();
    if (item.length === 0) {
      return '未注明事项';
    }
    return item;
  }

  private resolveCategory(message: string): string {
    if (message.includes('吃') || message.includes('喝') || message.includes('餐') ||
      message.includes('饭') || message.includes('面') || message.includes('咖啡') || message.includes('奶茶')) {
      return '餐饮';
    }
    if (message.includes('地铁') || message.includes('公交') || message.includes('打车') || message.includes('出租车')) {
      return '交通';
    }
    if (message.includes('买') || message.includes('购物') || message.includes('衣服') || message.includes('鞋')) {
      return '购物';
    }
    return '其他';
  }

  private padNumber(value: number): string {
    if (value < 10) {
      return `0${value}`;
    }
    return value.toString();
  }
}
