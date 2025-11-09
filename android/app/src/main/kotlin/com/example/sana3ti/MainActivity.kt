package com.example.sana3ti

import android.app.NotificationChannel
import android.app.NotificationManager
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
	override fun onCreate(savedInstanceState: android.os.Bundle?) {
		super.onCreate(savedInstanceState)
		createNotificationChannel()
	}

	private fun createNotificationChannel() {
		if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
			val channelId = "high_importance_channel"
			val name = "High importance notifications"
			val descriptionText = "Used for important notifications."
			val importance = NotificationManager.IMPORTANCE_HIGH

			// Custom sound in res/raw/nokia_3310.mp3
			val soundUri = Uri.parse("android.resource://$packageName/raw/nokia_3310")
			val audioAttributes = AudioAttributes.Builder()
				.setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
				.setUsage(AudioAttributes.USAGE_NOTIFICATION)
				.build()

			val channel = NotificationChannel(channelId, name, importance)
			channel.description = descriptionText
			channel.setSound(soundUri, audioAttributes)

			val notificationManager = getSystemService(NotificationManager::class.java)
			notificationManager.createNotificationChannel(channel)
		}
	}
}
