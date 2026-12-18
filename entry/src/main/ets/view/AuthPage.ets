import { AuthViewModel } from '../viewmodel/AuthViewModel';

@ComponentV2
export struct AuthPage {
  @Param viewModel: AuthViewModel = new AuthViewModel();
  @Event onLoginSuccess: () => void = () => {};

  private async submitForm(): Promise<void> {
    await this.viewModel.submit();
    if (this.viewModel.isAuthenticated) {
      this.onLoginSuccess();
    }
  }

  build() {
    Column() {
      Blank()
      Column() {
        Text($r('app.string.testmd_brand'))
          .fontSize($r('app.float.testmd_font_hero'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.testmd_text_primary'))
          .width('100%')
        Text(this.viewModel.isRegistering ? $r('app.string.testmd_auth_register_subtitle') :
          $r('app.string.testmd_auth_login_subtitle'))
          .fontSize($r('app.float.testmd_font_body'))
          .fontColor($r('app.color.testmd_text_secondary'))
          .width('100%')
          .margin({ top: $r('app.float.testmd_space_s'), bottom: $r('app.float.testmd_space_xl') })

        if (this.viewModel.isRegistering) {
          TextInput({ text: this.viewModel.username, placeholder: $r('app.string.testmd_auth_username') })
            .fontSize($r('app.float.testmd_font_body'))
            .fontColor($r('app.color.testmd_text_primary'))
            .backgroundColor($r('app.color.testmd_surface'))
            .borderRadius($r('app.float.testmd_radius_m'))
            .height($r('app.float.testmd_input_height'))
            .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_m') })
            .onChange((value: string) => this.viewModel.username = value)
          TextInput({ text: this.viewModel.email, placeholder: $r('app.string.testmd_auth_email_required') })
            .type(InputType.Email)
            .fontSize($r('app.float.testmd_font_body'))
            .fontColor($r('app.color.testmd_text_primary'))
            .backgroundColor($r('app.color.testmd_surface'))
            .borderRadius($r('app.float.testmd_radius_m'))
            .height($r('app.float.testmd_input_height'))
            .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_m') })
            .margin({ top: $r('app.float.testmd_space_m') })
            .onChange((value: string) => this.viewModel.email = value)
        } else {
          TextInput({ text: this.viewModel.identifier, placeholder: $r('app.string.testmd_auth_identifier') })
            .fontSize($r('app.float.testmd_font_body'))
            .fontColor($r('app.color.testmd_text_primary'))
            .backgroundColor($r('app.color.testmd_surface'))
            .borderRadius($r('app.float.testmd_radius_m'))
            .height($r('app.float.testmd_input_height'))
            .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_m') })
            .onChange((value: string) => this.viewModel.identifier = value)
        }
        TextInput({ text: this.viewModel.password, placeholder: $r('app.string.testmd_auth_password') })
          .type(InputType.Password)
          .fontSize($r('app.float.testmd_font_body'))
          .fontColor($r('app.color.testmd_text_primary'))
          .backgroundColor($r('app.color.testmd_surface'))
          .borderRadius($r('app.float.testmd_radius_m'))
          .height($r('app.float.testmd_input_height'))
          .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_m') })
          .margin({ top: $r('app.float.testmd_space_m') })
          .onChange((value: string) => this.viewModel.password = value)

        if (this.viewModel.successMessage.length > 0) {
          Text(this.viewModel.successMessage)
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_accent'))
            .width('100%')
            .margin({ top: $r('app.float.testmd_space_m') })
        }

        if (this.viewModel.errorMessage.length > 0) {
          Text(this.viewModel.errorMessage)
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_danger'))
            .width('100%')
            .margin({ top: $r('app.float.testmd_space_m') })
        }

        Text(this.viewModel.isSubmitting ? $r('app.string.testmd_auth_processing') :
          (this.viewModel.isRegistering ? $r('app.string.testmd_auth_register') : $r('app.string.testmd_auth_login')))
          .fontSize($r('app.float.testmd_font_body'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.testmd_surface'))
          .textAlign(TextAlign.Center)
          .width('100%')
          .height($r('app.float.testmd_input_height'))
          .backgroundColor($r('app.color.testmd_accent'))
          .borderRadius($r('app.float.testmd_radius_m'))
          .margin({ top: $r('app.float.testmd_space_l') })
          .onClick(() => this.submitForm())

        Row() {
          Text(this.viewModel.isRegistering ? $r('app.string.testmd_auth_has_account') :
            $r('app.string.testmd_auth_no_account'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_text_secondary'))
          Text(this.viewModel.isRegistering ? $r('app.string.testmd_auth_go_login') :
            $r('app.string.testmd_auth_go_register'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_accent'))
            .margin({ left: $r('app.float.testmd_space_xs') })
            .onClick(() => this.viewModel.toggleMode())
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .margin({ top: $r('app.float.testmd_space_l') })
      }
      .width('100%')
      .padding($r('app.float.testmd_space_xl'))
      .backgroundColor($r('app.color.testmd_surface'))
      .borderRadius($r('app.float.testmd_radius_m'))
      Blank()
    }
    .width('100%')
    .height('100%')
    .padding({ left: $r('app.float.testmd_space_l'), right: $r('app.float.testmd_space_l') })
    .backgroundColor($r('app.color.testmd_page_background'))
  }
}
