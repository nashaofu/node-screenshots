import assert from 'node:assert/strict'
import test from 'node:test'
import { Image, Monitor } from '../index.js'

test('Image', () => {
  const monitor = Monitor.fromPoint(100, 100)

  const image = monitor?.captureImageSync()

  assert.ok(image instanceof Image)
  assert.ok(image.cropSync(10, 10, 10, 10) instanceof Image)
  assert.ok(Buffer.isBuffer(image.toJpegSync()))
  assert.ok(Buffer.isBuffer(image.toBmpSync()))
  assert.ok(Buffer.isBuffer(image.toPngSync()))
  assert.ok(Buffer.isBuffer(image.toRawSync()))
})
