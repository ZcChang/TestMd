import { describe, beforeAll, beforeEach, afterEach, afterAll, it, expect } from '@ohos/hypium';
import { ExpenseParser } from '../main/ets/model/ExpenseParser';

export default function localUnitTest() {
  describe('localUnitTest', () => {
    // Defines a test suite. Two parameters are supported: test suite name and test suite function.
    beforeAll(() => {
      // Presets an action, which is performed only once before all test cases of the test suite start.
      // This API supports only one parameter: preset action function.
    });
    beforeEach(() => {
      // Presets an action, which is performed before each unit test case starts.
      // The number of execution times is the same as the number of test cases defined by **it**.
      // This API supports only one parameter: preset action function.
    });
    afterEach(() => {
      // Presets a clear action, which is performed after each unit test case ends.
      // The number of execution times is the same as the number of test cases defined by **it**.
      // This API supports only one parameter: clear action function.
    });
    afterAll(() => {
      // Presets a clear action, which is performed after all test cases of the test suite end.
      // This API supports only one parameter: clear action function.
    });
    it('assertContain', 0, () => {
      // Defines a test case. This API supports three parameters: test case name, filter parameter, and test case function.
      let a = 'abc';
      let b = 'b';
      // Defines a variety of assertion methods, which are used to declare expected boolean conditions.
      expect(a).assertContain(b);
      expect(a).assertEqual(a);
    });
    it('extracts an expense item, amount, category, and yesterday date', 0, () => {
      const parser: ExpenseParser = new ExpenseParser();
      const draft = parser.parse('昨天晚饭吃了牛肉面，花了 28 元', new Date(2026, 11, 18));

      expect(draft !== null).assertTrue();
      if (draft !== null) {
        expect(draft.item).assertEqual('牛肉面');
        expect(draft.amount).assertEqual(28);
        expect(draft.category).assertEqual('餐饮');
        expect(draft.date).assertEqual('2026-12-17');
      }
    });
    it('rejects an expense message without a recognizable amount', 0, () => {
      const parser: ExpenseParser = new ExpenseParser();

      expect(parser.parse('今天吃了牛肉面')).assertEqual(null);
    });
  });
}
