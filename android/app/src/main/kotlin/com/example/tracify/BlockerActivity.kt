package com.example.tracify

import android.os.Bundle
import android.widget.Button
import android.widget.TextView
import android.app.Activity

class BlockerActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Simple programmatic UI for the blocker screen
        val layout = android.widget.LinearLayout(this).apply {
            orientation = android.widget.LinearLayout.VERTICAL
            gravity = android.view.Gravity.CENTER
            setBackgroundColor(android.graphics.Color.parseColor("#1A1A1A"))
            setPadding(50, 50, 50, 50)
        }

        val icon = TextView(this).apply {
            text = "🚫"
            textSize = 80f
            gravity = android.view.Gravity.CENTER
        }

        val title = TextView(this).apply {
            text = "Tracify Lockdown"
            textSize = 28f
            setTextColor(android.graphics.Color.WHITE)
            setTypeface(null, android.graphics.Typeface.BOLD)
            gravity = android.view.Gravity.CENTER
            setPadding(0, 40, 0, 20)
        }

        val message = TextView(this).apply {
            text = "You have reached your limit or Study Mode is active. Focus on what matters!"
            textSize = 16f
            setTextColor(android.graphics.Color.LTGRAY)
            gravity = android.view.Gravity.CENTER
            setPadding(0, 0, 0, 60)
        }

        val button = Button(this).apply {
            text = "GO BACK TO TRACIFY"
            setBackgroundColor(android.graphics.Color.parseColor("#4F46E5"))
            setTextColor(android.graphics.Color.WHITE)
            setPadding(40, 20, 40, 20)
            setOnClickListener {
                val intent = packageManager.getLaunchIntentForPackage(packageName)
                startActivity(intent)
                finish()
            }
        }

        layout.addView(icon)
        layout.addView(title)
        layout.addView(message)
        layout.addView(button)

        setContentView(layout)
    }

    override fun onBackPressed() {
        // Disable back button to prevent bypass
    }
}
