package io.github.moranetz.readtheroom.android

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import io.github.moranetz.readtheroom.android.data.RTRRepository
import io.github.moranetz.readtheroom.android.ui.RTRApp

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
