import { ExpenseChatViewModel } from '../viewmodel/ExpenseChatViewModel';
import { MyViewModel } from '../viewmodel/MyViewModel';
import { ChatMessage } from '../model/ExpenseRecord';
import { MyPage } from '../view/MyPage';
import { AuthViewModel } from '../viewmodel/AuthViewModel';
import { AuthPage } from '../view/AuthPage';

@Entry
@ComponentV2
struct Index {
  @Local viewModel: ExpenseChatViewModel = new ExpenseChatViewModel();
  @Local profileViewModel: MyViewModel = new MyViewModel();
  @Local authViewModel: AuthViewModel = new AuthViewModel();
  @Local inputText: string = '';
  @Local selectedTab: number = 0;
  @Local isLedgerInitialized: boolean = false;

  aboutToAppear(): void {
    this.authViewModel.initialize(this.getUIContext().getHostContext()).then(() => {
      if (this.authViewModel.isAuthenticated) {
        this.initializeLedger();
      }
    });
  }

  private initializeLedger(): void {
    if (this.isLedgerInitialized) {
      return;
    }
    this.isLedgerInitialized = true;
    this.profileViewModel.nickname = this.authViewModel.displayName;
    this.viewModel.initialize(this.getUIContext().getHostContext());
  }

  private sendCurrentMessage(): void {
    const message: string = this.inputText.trim();
    if (message.length === 0) {
      return;
    }
    this.inputText = '';
    this.viewModel.sendMessage(message);
  }

  build() {
    Column() {
      if (this.authViewModel.isChecking) {
        Blank()
        Text($r('app.string.testmd_auth_loading'))
          .fontSize($r('app.float.testmd_font_body'))
          .fontColor($r('app.color.testmd_text_secondary'))
        Blank()
      } else if (!this.authViewModel.isAuthenticated) {
        AuthPage({ viewModel: this.authViewModel, onLoginSuccess: () => this.initializeLedger() })
      } else {
        Column() {
      if (this.selectedTab === 0) {
        Column() {
          Row() {
        Column() {
          Text($r('app.string.testmd_brand'))
            .fontSize($r('app.float.testmd_font_title'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.testmd_text_primary'))
          Text($r('app.string.testmd_chat_subtitle'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_text_secondary'))
            .margin({ top: $r('app.float.testmd_space_xs') })
        }
        .alignItems(HorizontalAlign.Start)
        Blank()
        Column() {
          Text($r('app.string.testmd_today_spent'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_text_secondary'))
          Text(`¥${this.viewModel.totalToday}`)
            .fontSize($r('app.float.testmd_font_title'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.testmd_price'))
            .margin({ top: $r('app.float.testmd_space_xs') })
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .padding($r('app.float.testmd_space_m'))
      .backgroundColor($r('app.color.testmd_surface'))
      .borderRadius($r('app.float.testmd_radius_m'))

      List() {
        ForEach(this.viewModel.messages, (message: ChatMessage) => {
          ListItem() {
            Row() {
              if (message.isUser) {
                Blank()
              }
              Text(message.text)
                .fontSize($r('app.float.testmd_font_body'))
                .fontColor(message.isUser ? $r('app.color.testmd_surface') : $r('app.color.testmd_text_primary'))
                .padding($r('app.float.testmd_space_m'))
                .backgroundColor(message.isUser ? $r('app.color.testmd_accent') : $r('app.color.testmd_surface'))
                .borderRadius($r('app.float.testmd_radius_m'))
                .constraintSize({ maxWidth: '84%' })
              if (!message.isUser) {
                Blank()
              }
            }
            .width('100%')
            .margin({ top: $r('app.float.testmd_space_s'), bottom: $r('app.float.testmd_space_xs') })
          }
        }, (message: ChatMessage) => message.id.toString())
      }
      .layoutWeight(1)
      .width('100%')
      .margin({ top: $r('app.float.testmd_space_m'), bottom: $r('app.float.testmd_space_s') })
      .divider({ strokeWidth: $r('app.float.testmd_border_width'), color: $r('app.color.testmd_divider') })

      if (this.viewModel.messages.length <= 1) {
        Row({ space: $r('app.float.testmd_space_s') }) {
          Text($r('app.string.testmd_expense_sample_food'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_accent'))
            .padding($r('app.float.testmd_space_s'))
            .backgroundColor($r('app.color.testmd_accent_soft'))
            .borderRadius($r('app.float.testmd_radius_round'))
            .onClick(() => this.viewModel.sendSample('今天午饭吃了牛肉面，花了 28 元'))
          Text($r('app.string.testmd_expense_sample_transit'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_accent'))
            .padding($r('app.float.testmd_space_s'))
            .backgroundColor($r('app.color.testmd_accent_soft'))
            .borderRadius($r('app.float.testmd_radius_round'))
            .onClick(() => this.viewModel.sendSample('今天打车花了 35 元'))
        }
        .width('100%')
        .margin({ bottom: $r('app.float.testmd_space_s') })
      }

      Row() {
        TextInput({ text: this.inputText, placeholder: $r('app.string.testmd_expense_placeholder') })
          .fontSize($r('app.float.testmd_font_body'))
          .fontColor($r('app.color.testmd_text_primary'))
          .placeholderColor($r('app.color.testmd_text_tertiary'))
          .backgroundColor($r('app.color.testmd_surface'))
          .borderRadius($r('app.float.testmd_radius_m'))
          .layoutWeight(1)
          .height($r('app.float.testmd_input_height'))
          .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_s') })
          .onChange((value: string) => {
            this.inputText = value;
          })
          .onSubmit(() => this.sendCurrentMessage())
        Text($r('app.string.testmd_send_button'))
          .fontSize($r('app.float.testmd_font_body'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.testmd_surface'))
          .textAlign(TextAlign.Center)
          .width($r('app.float.testmd_button_width'))
          .height($r('app.float.testmd_input_height'))
          .backgroundColor($r('app.color.testmd_accent'))
          .borderRadius($r('app.float.testmd_radius_m'))
          .margin({ left: $r('app.float.testmd_space_s') })
          .onClick(() => this.sendCurrentMessage())
      }
      .width('100%')
        }
        .width('100%')
        .layoutWeight(1)
      } else {
        MyPage({ profileViewModel: this.profileViewModel, expenseViewModel: this.viewModel,
          authViewModel: this.authViewModel })
          .width('100%')
          .layoutWeight(1)
      }

      Row() {
        Column() {
          Text($r('app.string.testmd_tab_ledger_icon'))
            .fontSize($r('app.float.testmd_font_title'))
            .fontColor(this.selectedTab === 0 ? $r('app.color.testmd_accent') : $r('app.color.testmd_text_tertiary'))
          Text($r('app.string.testmd_tab_ledger'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor(this.selectedTab === 0 ? $r('app.color.testmd_accent') : $r('app.color.testmd_text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => this.selectedTab = 0)
        Column() {
          Text($r('app.string.testmd_tab_my_icon'))
            .fontSize($r('app.float.testmd_font_title'))
            .fontColor(this.selectedTab === 1 ? $r('app.color.testmd_accent') : $r('app.color.testmd_text_tertiary'))
          Text($r('app.string.testmd_tab_my'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor(this.selectedTab === 1 ? $r('app.color.testmd_accent') : $r('app.color.testmd_text_tertiary'))
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => this.selectedTab = 1)
      }
      .width('100%')
      .height($r('app.float.testmd_navigation_height'))
      .padding({ top: $r('app.float.testmd_space_s'), bottom: $r('app.float.testmd_space_s') })
      .backgroundColor($r('app.color.testmd_surface'))
      .border({ width: { top: $r('app.float.testmd_border_width') }, color: $r('app.color.testmd_divider') })
      .margin({ left: $r('app.float.testmd_navigation_bleed'), right: $r('app.float.testmd_navigation_bleed') })
    }
    .width('100%')
    .height('100%')
    .padding({ left: $r('app.float.testmd_space_l'), right: $r('app.float.testmd_space_l'), top: $r('app.float.testmd_space_l') })
    }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.testmd_page_background'))
  }
}
