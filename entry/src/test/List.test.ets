import localUnitTest from './LocalUnit.test';
import expenseChatViewModelTest from './ExpenseChatViewModel.test';
import authViewModelTest from './AuthViewModel.test';

export default function testsuite() {
  localUnitTest();
  expenseChatViewModelTest();
  authViewModelTest();
}
