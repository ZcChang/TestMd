import { ExpenseChatViewModel } from '../viewmodel/ExpenseChatViewModel';
import { MyViewModel } from '../viewmodel/MyViewModel';
import { AuthViewModel } from '../viewmodel/AuthViewModel';
import { ShowDialogSuccessResponse } from '@kit.ArkUI';

@ComponentV2
export struct MyPage {
  @Param profileViewModel: MyViewModel = new MyViewModel();
  @Param expenseViewModel: ExpenseChatViewModel = new ExpenseChatViewModel();
  @Param authViewModel: AuthViewModel = new AuthViewModel();
  @Local isSettingsVisible: boolean = false;

  private showCacheDialog(): void {
    this.getUIContext().getPromptAction().showDialog({
      title: $r('app.string.testmd_clear_cache_title'),
      message: $r('app.string.testmd_clear_cache_message'),
      buttons: [
        { text: $r('app.string.testmd_cancel'), color: $r('app.color.testmd_text_secondary') },
        { text: $r('app.string.testmd_confirm_clear'), color: $r('app.color.testmd_accent') }
      ]
    }).then((result: ShowDialogSuccessResponse) => {
      if (result.index === 1) {
        this.expenseViewModel.clearConversationCache();
      }
    });
  }

  private showLogoutDialog(): void {
    this.getUIContext().getPromptAction().showDialog({
      title: $r('app.string.testmd_logout_title'),
      message: $r('app.string.testmd_logout_message'),
      buttons: [
        { text: $r('app.string.testmd_cancel'), color: $r('app.color.testmd_text_secondary') },
        { text: $r('app.string.testmd_confirm_logout'), color: $r('app.color.testmd_danger') }
      ]
    }).then((result: ShowDialogSuccessResponse) => {
      if (result.index === 1) {
        this.authViewModel.logout();
      }
    });
  }

  @Builder
  private profileRow(label: Resource, detail: Resource, action: () => void, destructive: boolean = false) {
    Row() {
      Text(label)
        .fontSize($r('app.float.testmd_font_body'))
        .fontColor(destructive ? $r('app.color.testmd_danger') : $r('app.color.testmd_text_primary'))
      Blank()
      Text(detail)
        .fontSize($r('app.float.testmd_font_small'))
        .fontColor($r('app.color.testmd_text_tertiary'))
        .margin({ right: $r('app.float.testmd_space_s') })
    }
    .width('100%')
    .height($r('app.float.testmd_profile_row_height'))
    .onClick(action)
  }

  build() {
    Column() {
      if (this.isSettingsVisible) {
        Row() {
          Text($r('app.string.testmd_back'))
            .fontSize($r('app.float.testmd_font_body'))
            .fontColor($r('app.color.testmd_text_primary'))
            .onClick(() => this.isSettingsVisible = false)
          Text($r('app.string.testmd_settings_title'))
            .fontSize($r('app.float.testmd_font_title'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.testmd_text_primary'))
            .margin({ left: $r('app.float.testmd_space_m') })
          Blank()
        }
        .width('100%')
        .height($r('app.float.testmd_profile_row_height'))

        Column() {
          Row() {
            Text($r('app.string.testmd_data_storage'))
              .fontSize($r('app.float.testmd_font_body'))
              .fontColor($r('app.color.testmd_text_primary'))
            Blank()
            Text($r('app.string.testmd_local_encrypted'))
              .fontSize($r('app.float.testmd_font_small'))
              .fontColor($r('app.color.testmd_text_secondary'))
          }
          .width('100%')
          .height($r('app.float.testmd_profile_row_height'))
          this.profileRow($r('app.string.testmd_clear_cache'), $r('app.string.testmd_cache_hint'),
            () => this.showCacheDialog())
          this.profileRow($r('app.string.testmd_logout'), $r('app.string.testmd_logout_hint'),
            () => this.showLogoutDialog(), true)
        }
        .width('100%')
        .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_m') })
        .backgroundColor($r('app.color.testmd_surface'))
        .borderRadius($r('app.float.testmd_radius_m'))
        .margin({ top: $r('app.float.testmd_space_m') })
        Blank()
      } else {
        Text($r('app.string.testmd_my_title'))
          .fontSize($r('app.float.testmd_font_heading'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.testmd_text_primary'))
          .width('100%')
          .margin({ bottom: $r('app.float.testmd_space_m') })

        Scroll() {
          Column() {
            Row() {
          Text(this.profileViewModel.avatarMark)
                .fontSize($r('app.float.testmd_font_heading'))
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.testmd_surface'))
                .textAlign(TextAlign.Center)
                .width($r('app.float.testmd_avatar_size'))
                .height($r('app.float.testmd_avatar_size'))
                .backgroundColor($r('app.color.testmd_accent'))
                .borderRadius($r('app.float.testmd_radius_round'))
              Column() {
                Text(this.profileViewModel.nickname)
                  .fontSize($r('app.float.testmd_font_title'))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.testmd_text_primary'))
                Text($r('app.string.testmd_local_profile'))
                  .fontSize($r('app.float.testmd_font_small'))
                  .fontColor($r('app.color.testmd_text_secondary'))
                  .margin({ top: $r('app.float.testmd_space_xs') })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              .margin({ left: $r('app.float.testmd_space_m') })
              Text($r('app.string.testmd_profile_edit_hint'))
                .fontSize($r('app.float.testmd_font_small'))
                .fontColor($r('app.color.testmd_text_tertiary'))
            }
            .width('100%')
            .padding($r('app.float.testmd_space_m'))
            .backgroundColor($r('app.color.testmd_surface'))
            .borderRadius($r('app.float.testmd_radius_m'))

            Row() {
              Column() {
                Text($r('app.string.testmd_user_level'))
                  .fontSize($r('app.float.testmd_font_small'))
                  .fontColor($r('app.color.testmd_text_secondary'))
                Text(`${this.profileViewModel.levelLabel} · ${this.profileViewModel.levelName}`)
                  .fontSize($r('app.float.testmd_font_title'))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.testmd_accent'))
                  .margin({ top: $r('app.float.testmd_space_s') })
              }
              .alignItems(HorizontalAlign.Start)
              Blank()
              Text($r('app.string.testmd_level_demo'))
                .fontSize($r('app.float.testmd_font_small'))
                .fontColor($r('app.color.testmd_text_tertiary'))
            }
            .width('100%')
            .padding($r('app.float.testmd_space_m'))
            .backgroundColor($r('app.color.testmd_accent_soft'))
            .borderRadius($r('app.float.testmd_radius_m'))
            .margin({ top: $r('app.float.testmd_space_m') })

            Column() {
              this.profileRow($r('app.string.testmd_settings_title'), $r('app.string.testmd_settings_hint'),
                () => this.isSettingsVisible = true)
              this.profileRow($r('app.string.testmd_clear_cache'), $r('app.string.testmd_cache_hint'),
                () => this.showCacheDialog())
              this.profileRow($r('app.string.testmd_logout'), $r('app.string.testmd_logout_hint'),
                () => this.showLogoutDialog(), true)
            }
            .width('100%')
            .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_m') })
            .backgroundColor($r('app.color.testmd_surface'))
            .borderRadius($r('app.float.testmd_radius_m'))
            .margin({ top: $r('app.float.testmd_space_m') })
          }
          .width('100%')
        }
        .layoutWeight(1)
        .width('100%')
      }
    }
    .width('100%')
    .height('100%')
  }
}
