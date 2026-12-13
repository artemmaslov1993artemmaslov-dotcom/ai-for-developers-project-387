import { expect, test } from '@playwright/test'
import {
  OWNER_TIME_ZONE,
  bookSlot,
  createEventType,
  dateWithoutWeekday,
  selectDayWithSlots,
  slotButtons,
  uniqueSuffix,
  waitForAvailability,
} from './helpers'
import type { EventTypeInput, GuestInput } from './helpers'

test('a guest books adjacent slots without a topic and sees no empty topic', async ({ page }) => {
  const suffix = uniqueSuffix()
  const eventType: EventTypeInput = {
    title: `E2E без темы ${suffix}`,
    durationMinutes: 30,
  }
  const firstGuest: GuestInput = {
    name: `Первый гость без темы ${suffix}`,
    email: `first-no-topic-${suffix}@example.com`,
  }
  const secondGuest: GuestInput = {
    name: `Второй гость без темы ${suffix}`,
    email: `second-no-topic-${suffix}@example.com`,
  }

  const { id } = await createEventType(page, eventType)

  await page.goto(`/events/${id}`)
  await waitForAvailability(page)

  const { dateLabel } = await selectDayWithSlots(page, 2)
  const firstSlot = slotButtons(page).nth(0)
  const secondSlot = slotButtons(page).nth(1)
  const firstSlotLabel = (await firstSlot.innerText()).trim()
  const secondSlotLabel = (await secondSlot.innerText()).trim()

  expect(secondSlotLabel.split('–')[0]).toBe(firstSlotLabel.split('–')[1])

  await firstSlot.click()
  await bookSlot(page, firstGuest)
  await expect(page.getByRole('heading', { name: 'Бронирование создано' })).toBeVisible()
  await expect(page.getByText(/^Тема:/)).toHaveCount(0)
  await expect(page.getByText(/^Комментарий:/)).toHaveCount(0)

  await page.getByRole('button', { name: 'Выбрать другое время' }).click()
  await waitForAvailability(page)
  await page.getByRole('button', { name: dateLabel, exact: true }).click()
  await page.getByRole('button', { name: secondSlotLabel, exact: true }).click()
  await bookSlot(page, secondGuest)
  await expect(page.getByRole('heading', { name: 'Бронирование создано' })).toBeVisible()
  await expect(page.getByText(/^Тема:/)).toHaveCount(0)

  await page.goto('/bookings')
  const bookingDate = dateWithoutWeekday(dateLabel)
  await expect(page.getByRole('heading', { name: 'Бронирования' })).toBeVisible()
  await expect(page.getByText(firstGuest.name, { exact: true })).toBeVisible()
  await expect(page.getByText(secondGuest.name, { exact: true })).toBeVisible()
  await expect(
    page.getByText(`${bookingDate}, ${firstSlotLabel} (${OWNER_TIME_ZONE})`),
  ).toBeVisible()
  await expect(
    page.getByText(`${bookingDate}, ${secondSlotLabel} (${OWNER_TIME_ZONE})`),
  ).toBeVisible()
  const firstCard = page.getByText(firstGuest.email, { exact: true }).locator('..')
  const secondCard = page.getByText(secondGuest.email, { exact: true }).locator('..')
  await expect(firstCard.getByText(/^Тема:/)).toHaveCount(0)
  await expect(secondCard.getByText(/^Тема:/)).toHaveCount(0)
})
