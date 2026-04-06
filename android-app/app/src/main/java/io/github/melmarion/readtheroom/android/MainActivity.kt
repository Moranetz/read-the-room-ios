package io.github.melmarion.readtheroom.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import io.github.melmarion.readtheroom.android.data.RTRRepository
import io.github.melmarion.readtheroom.android.ui.RTRApp

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        val repository = RTRRepository(applicationContext)
        setContent {
            RTRApp(repository = repository)
        }
    }
}
