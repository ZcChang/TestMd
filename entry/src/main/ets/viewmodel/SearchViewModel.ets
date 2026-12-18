export class DemoOffer {
  store: string;
  description: string;
  price: string;

  constructor(store: string, description: string, price: string) {
    this.store = store;
    this.description = description;
    this.price = price;
  }
}

@ObservedV2
export class SearchViewModel {
  @Trace query: string = '';
  @Trace hasSearched: boolean = false;
  @Trace offers: DemoOffer[] = [];

  search(): void {
    const normalizedQuery: string = this.query.trim();
    this.query = normalizedQuery;
    this.hasSearched = true;
    this.offers = this.createSampleOffers(normalizedQuery);
    this.offers.sort((firstOffer: DemoOffer, secondOffer: DemoOffer) => {
      return Number(firstOffer.price) - Number(secondOffer.price);
    });
  }

  searchSample(sampleName: string): void {
    this.query = sampleName;
    this.search();
  }

  private createSampleOffers(query: string): DemoOffer[] {
    if (query.includes('耳机') || query.includes('耳塞')) {
      return [
        new DemoOffer('京东', '无线蓝牙耳机 · 示例商品', '129.00'),
        new DemoOffer('淘宝', '轻巧降噪耳机 · 示例商品', '119.00'),
        new DemoOffer('拼多多', '入门款蓝牙耳机 · 示例商品', '99.00'),
        new DemoOffer('抖音商城', '热门无线耳机 · 示例商品', '109.00')
      ];
    }
    if (query.includes('充电宝') || query.includes('移动电源')) {
      return [
        new DemoOffer('京东', '20000mAh 快充充电宝 · 示例商品', '89.00'),
        new DemoOffer('淘宝', '轻薄便携充电宝 · 示例商品', '79.00'),
        new DemoOffer('拼多多', '双向快充移动电源 · 示例商品', '69.00'),
        new DemoOffer('抖音商城', '大容量随身充电宝 · 示例商品', '75.00')
      ];
    }
    if (query.includes('咖啡')) {
      return [
        new DemoOffer('京东', '阿拉比卡咖啡豆 · 示例商品', '58.00'),
        new DemoOffer('淘宝', '精品烘焙咖啡豆 · 示例商品', '52.00'),
        new DemoOffer('拼多多', '意式拼配咖啡豆 · 示例商品', '45.00'),
        new DemoOffer('抖音商城', '新鲜烘焙咖啡豆 · 示例商品', '49.00')
      ];
    }
    return [];
  }
}
