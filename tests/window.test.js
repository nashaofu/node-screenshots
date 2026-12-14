import assert from 'node:assert/strict'
import test from 'node:test'
import { Window } from '../index.js'

test('Window.all()', () => {
  let windows = Window.all()
  assert.ok(windows.length >= 0)
})
