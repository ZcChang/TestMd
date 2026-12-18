export class ExpenseDraft {
  item: string;
  amount: number;
  category: string;
  date: string;
  rawMessage: string;

  constructor(item: string, amount: number, category: string, date: string, rawMessage: string) {
    this.item = item;
    this.amount = amount;
    this.category = category;
    this.date = date;
    this.rawMessage = rawMessage;
  }
}

export class ExpenseRecord extends ExpenseDraft {
  id: number;

  constructor(id: number, draft: ExpenseDraft) {
    super(draft.item, draft.amount, draft.category, draft.date, draft.rawMessage);
    this.id = id;
  }
}

export class ChatMessage {
  id: number;
  isUser: boolean;
  text: string;

  constructor(id: number, isUser: boolean, text: string) {
    this.id = id;
    this.isUser = isUser;
    this.text = text;
  }
}
