import { test as baseTest } from '@playwright/test'
import LoginPage from '../pages/login-page'


interface Fixtures {
  loginPage: LoginPage
}

const test = baseTest.extend<Fixtures>({

  loginPage: async ({ page }, use) => {
    await use(new LoginPage(page))
  }
})

export default test
export { expect } from '@playwright/test'
