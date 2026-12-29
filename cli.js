#!/usr/bin/env node
const { spawn } = require('child_process')
const path = require('path')
const electron = require('electron')

const proc = spawn(electron, [path.join(__dirname, '.')], {
  detached: true,
  stdio: 'ignore'
})
proc.unref()
