import { DemoOffer, SearchViewModel } from '../viewmodel/SearchViewModel';

@Entry
@ComponentV2
struct Index {
  @Local viewModel: SearchViewModel = new SearchViewModel();

  build() {
    Column() {
      Row() {
        Text($r('app.string.testmd_brand'))
          .fontSize($r('app.float.testmd_font_title'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.testmd_text_primary'))
        Blank()
        Text($r('app.string.testmd_demo_badge'))
          .fontSize($r('app.float.testmd_font_small'))
          .fontColor($r('app.color.testmd_accent'))
          .padding({ left: $r('app.float.testmd_space_s'), right: $r('app.float.testmd_space_s'), top: $r('app.float.testmd_space_xs'), bottom: $r('app.float.testmd_space_xs') })
          .backgroundColor($r('app.color.testmd_accent_soft'))
          .borderRadius($r('app.float.testmd_radius_round'))
      }
      .width('100%')

      if (!this.viewModel.hasSearched) {
        Column() {
          Text($r('app.string.testmd_home_title'))
            .fontSize($r('app.float.testmd_font_hero'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.testmd_text_primary'))
            .textAlign(TextAlign.Center)
          Text($r('app.string.testmd_home_subtitle'))
            .fontSize($r('app.float.testmd_font_body'))
            .fontColor($r('app.color.testmd_text_secondary'))
            .margin({ top: $r('app.float.testmd_space_s') })
        }
        .width('100%')
        .margin({ top: $r('app.float.testmd_space_xl'), bottom: $r('app.float.testmd_space_l') })
      } else {
        Column() {
          Text($r('app.string.testmd_result_heading'))
            .fontSize($r('app.float.testmd_font_title'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.testmd_text_primary'))
          Text(this.viewModel.query)
            .fontSize($r('app.float.testmd_font_body'))
            .fontColor($r('app.color.testmd_text_secondary'))
            .margin({ top: $r('app.float.testmd_space_xs') })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: $r('app.float.testmd_space_l'), bottom: $r('app.float.testmd_space_m') })
      }

      Row() {
        TextInput({ text: this.viewModel.query, placeholder: $r('app.string.testmd_search_placeholder') })
          .fontSize($r('app.float.testmd_font_body'))
          .fontColor($r('app.color.testmd_text_primary'))
          .placeholderColor($r('app.color.testmd_text_tertiary'))
          .backgroundColor($r('app.color.testmd_surface'))
          .borderRadius($r('app.float.testmd_radius_m'))
          .layoutWeight(1)
          .height($r('app.float.testmd_input_height'))
          .padding({ left: $r('app.float.testmd_space_m'), right: $r('app.float.testmd_space_s') })
          .onChange((value: string) => {
            this.viewModel.query = value;
          })
        Text($r('app.string.testmd_search_button'))
          .fontSize($r('app.float.testmd_font_body'))
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.testmd_surface'))
          .textAlign(TextAlign.Center)
          .width($r('app.float.testmd_button_width'))
          .height($r('app.float.testmd_input_height'))
          .backgroundColor($r('app.color.testmd_accent'))
          .borderRadius($r('app.float.testmd_radius_m'))
          .margin({ left: $r('app.float.testmd_space_s') })
          .onClick(() => {
            this.viewModel.search();
          })
      }
      .width('100%')

      if (!this.viewModel.hasSearched) {
        Column() {
          Text($r('app.string.testmd_try_search'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_text_secondary'))
            .width('100%')
          Row({ space: $r('app.float.testmd_space_s') }) {
            Text($r('app.string.testmd_sample_headphones'))
              .onClick(() => this.viewModel.searchSample('蓝牙耳机'))
            Text($r('app.string.testmd_sample_powerbank'))
              .onClick(() => this.viewModel.searchSample('充电宝'))
            Text($r('app.string.testmd_sample_coffee'))
              .onClick(() => this.viewModel.searchSample('咖啡'))
          }
          .width('100%')
          .margin({ top: $r('app.float.testmd_space_s') })
          .justifyContent(FlexAlign.Start)
        }
        .width('100%')
        .margin({ top: $r('app.float.testmd_space_l') })
      } else if (this.viewModel.offers.length > 0) {
        Column() {
          Text($r('app.string.testmd_demo_notice'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_warning_text'))
            .width('100%')
            .padding($r('app.float.testmd_space_s'))
            .backgroundColor($r('app.color.testmd_warning_soft'))
            .borderRadius($r('app.float.testmd_radius_s'))
            .margin({ bottom: $r('app.float.testmd_space_m') })
          Text($r('app.string.testmd_lowest_price'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_text_secondary'))
            .width('100%')
            .margin({ bottom: $r('app.float.testmd_space_s') })
          ForEach(this.viewModel.offers, (offer: DemoOffer) => {
            Row() {
              Column() {
                Text(offer.store)
                  .fontSize($r('app.float.testmd_font_body'))
                  .fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.testmd_text_primary'))
                Text(offer.description)
                  .fontSize($r('app.float.testmd_font_small'))
                  .fontColor($r('app.color.testmd_text_secondary'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .margin({ top: $r('app.float.testmd_space_xs') })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
              Text(`¥${offer.price}`)
                .fontSize($r('app.float.testmd_font_price'))
                .fontWeight(FontWeight.Bold)
                .fontColor($r('app.color.testmd_price'))
                .margin({ left: $r('app.float.testmd_space_s') })
            }
            .width('100%')
            .padding($r('app.float.testmd_space_m'))
            .backgroundColor($r('app.color.testmd_surface'))
            .borderRadius($r('app.float.testmd_radius_m'))
            .margin({ bottom: $r('app.float.testmd_space_s') })
          })
          Text($r('app.string.testmd_demo_footer'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_text_tertiary'))
            .textAlign(TextAlign.Center)
            .width('100%')
            .margin({ top: $r('app.float.testmd_space_s') })
        }
        .width('100%')
        .margin({ top: $r('app.float.testmd_space_l') })
      } else {
        Column() {
          Text($r('app.string.testmd_empty_title'))
            .fontSize($r('app.float.testmd_font_body'))
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.testmd_text_primary'))
          Text($r('app.string.testmd_empty_hint'))
            .fontSize($r('app.float.testmd_font_small'))
            .fontColor($r('app.color.testmd_text_secondary'))
            .textAlign(TextAlign.Center)
            .margin({ top: $r('app.float.testmd_space_s') })
          Text($r('app.string.testmd_sample_headphones'))
            .fontSize($r('app.float.testmd_font_body'))
            .fontColor($r('app.color.testmd_accent'))
            .margin({ top: $r('app.float.testmd_space_m') })
            .onClick(() => this.viewModel.searchSample('蓝牙耳机'))
        }
        .width('100%')
        .padding($r('app.float.testmd_space_l'))
        .margin({ top: $r('app.float.testmd_space_l') })
        .backgroundColor($r('app.color.testmd_surface'))
        .borderRadius($r('app.float.testmd_radius_m'))
      }
      Blank()
    }
    .width('100%')
    .height('100%')
    .padding({ left: $r('app.float.testmd_space_l'), right: $r('app.float.testmd_space_l'), top: $r('app.float.testmd_space_l'), bottom: $r('app.float.testmd_space_m') })
    .backgroundColor($r('app.color.testmd_page_background'))
  }
}
