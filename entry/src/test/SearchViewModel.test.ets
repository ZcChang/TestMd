import { describe, it, expect } from '@ohos/hypium';
import { SearchViewModel } from '../main/ets/viewmodel/SearchViewModel';

export default function searchViewModelTest() {
  describe('SearchViewModel', () => {
    it('trims the query and sorts headphone offers by ascending price', 0, () => {
      const viewModel: SearchViewModel = new SearchViewModel();
      viewModel.query = '  蓝牙耳机  ';

      viewModel.search();

      expect(viewModel.query).assertEqual('蓝牙耳机');
      expect(viewModel.hasSearched).assertTrue();
      expect(viewModel.offers.length).assertEqual(4);
      expect(viewModel.offers[0].price).assertEqual('99.00');
      expect(viewModel.offers[3].price).assertEqual('129.00');
    });

    it('shows no offers for a keyword outside the demo catalog', 0, () => {
      const viewModel: SearchViewModel = new SearchViewModel();
      viewModel.query = '书包';

      viewModel.search();

      expect(viewModel.hasSearched).assertTrue();
      expect(viewModel.offers.length).assertEqual(0);
    });

    it('loads the coffee demo offers when a sample is selected', 0, () => {
      const viewModel: SearchViewModel = new SearchViewModel();

      viewModel.searchSample('咖啡');

      expect(viewModel.query).assertEqual('咖啡');
      expect(viewModel.offers.length).assertEqual(4);
      expect(viewModel.offers[0].price).assertEqual('45.00');
    });
  });
}
