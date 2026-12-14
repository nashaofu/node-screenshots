import assert from 'node:assert/strict'
import test from 'node:test'
import { Monitor } from '../index.js'

test('Monitor.all()', () => {
  let monitors = Monitor.all()
  assert.ok(monitors.length >= 0)
})

test('Monitor.fromPoint(100, 100)', () => {
  let monitor = Monitor.fromPoint(100, 100)
  assert.notEqual(monitor, null)
  assert.ok(monitor instanceof Monitor)
})

test('Monitor.fromPoint(-1000, -1000)', () => {
  let monitor = Monitor.fromPoint(-1000, -1000)
  assert.equal(monitor, null)
})

test('monitor.captureImage()', async () => {
  let monitor = Monitor.fromPoint(100, 100)
  let image = await monitor.captureImage()
  assert.ok(image.width > 0)
  assert.ok(image.height > 0)
})

test('monitor.captureImageSync()', () => {
  let monitor = Monitor.fromPoint(100, 100)
  let image = monitor.captureImageSync()
  assert.ok(image.width > 0)
  assert.ok(image.height > 0)
})
