package io.github.melmarion.readtheroom.android.data

import android.content.Context
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

private val Context.dataStore by preferencesDataStore("rtr_state")

data class RTRLoadedState(
    val save: RTRSaveState,
    val scenarios: List<Scenario>,
    val characters: List<Character>
) {
    fun scenariosFor(characterId: String): List<Scenario> = scenarios.filter { it.characterId == characterId }
}

class RTRRepository(
    private val context: Context
) {
    private val json = Json { ignoreUnknownKeys = true }
    private val saveKey = stringPreferencesKey("rtr_save")
    private val loader = RTRScenarioLoader(context)

    val state: Flow<RTRLoadedState> = context.dataStore.data.map { prefs ->
        val save = prefs[saveKey]?.let { encoded ->
            runCatching { json.decodeFromString<RTRSaveState>(encoded) }.getOrDefault(RTRSaveState())
        } ?: RTRSaveState()
        RTRLoadedState(
            save = save,
            scenarios = loader.all(),
            characters = RTRContent.characters
        )
    }

    suspend fun completeScenario(scenarioId: String, gainedXp: Int) {
        context.dataStore.edit { prefs ->
            val current = prefs[saveKey]?.let { runCatching { json.decodeFromString<RTRSaveState>(it) }.getOrDefault(RTRSaveState()) } ?: RTRSaveState()
            val next = current.copy(
                xp = current.xp + gainedXp,
                completedScenarioIds = (current.completedScenarioIds + scenarioId).distinct()
            )
            prefs[saveKey] = json.encodeToString(next)
        }
    }
}
