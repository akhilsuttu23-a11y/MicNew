package com.yourcompany.voice_enhancer

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.yourcompany.voice_enhancer/audio"
    private lateinit var audioService: AudioProcessingService

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Start the service
        audioService = AudioProcessingService()
        val serviceIntent = Intent(this, AudioProcessingService::class.java)
        startService(serviceIntent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startBackgroundProcessing" -> {
                        audioService.startAudioProcessing()
                        result.success(true)
                    }
                    "stopBackgroundProcessing" -> {
                        audioService.stopAudioProcessing()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        val serviceIntent = Intent(this, AudioProcessingService::class.java)
        stopService(serviceIntent)
        super.onDestroy()
    }
}