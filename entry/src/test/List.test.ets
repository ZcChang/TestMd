import localUnitTest from './LocalUnit.test';
import searchViewModelTest from './SearchViewModel.test';

export default function testsuite() {
  localUnitTest();
  searchViewModelTest();
}
