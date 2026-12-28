package io.github.moranetz.readtheroom.android.ui

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.asPaddingValues
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBars
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.runtime.key
import androidx.compose.material3.TextButton
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.lifecycle.viewModelScope
import io.github.moranetz.readtheroom.android.data.Character
import io.github.moranetz.readtheroom.android.data.GameEngine
import io.github.moranetz.readtheroom.android.data.RTRColors
import io.github.moranetz.readtheroom.android.data.RTRLoadedState
import io.github.moranetz.readtheroom.android.data.RTRRepository
import io.github.moranetz.readtheroom.android.data.composeReply
import io.github.moranetz.readtheroom.android.data.RTRSaveState
import io.github.moranetz.readtheroom.android.data.ResponseOption
import io.github.moranetz.readtheroom.android.data.ResponseStep
import io.github.moranetz.readtheroom.android.data.Scenario
import io.github.moranetz.readtheroom.android.data.SkillScores
import kotlinx.coroutines.flow.SharingStarted
import kotlinx.coroutines.flow.stateIn
import kotlinx.coroutines.launch

private val Bg = Color(0xFF06070C)
private val TextPrimary = Color.White
private val TextDim = Color.White.copy(alpha = 0.45f)
private val Border = Color.White.copy(alpha = 0.08f)

data class RTRUiState(
    val selectedCharacterId: String? = null,
    val selectedChapter: Int = 0,
    val attempt: Int = 0
)

class RTRViewModel(
    private val repository: RTRRepository
) : ViewModel() {
    val loaded = repository.state.stateIn(
        viewModelScope,
        SharingStarted.WhileSubscribed(5_000),
        RTRLoadedState(RTRSaveState(), emptyList(), emptyList())
    )

    var uiState by mutableStateOf(RTRUiState())
        private set

    fun openThread(characterId: String, chapter: Int) {
        uiState = uiState.copy(selectedCharacterId = characterId, selectedChapter = chapter)
    }

    fun backToInbox() {
        uiState = uiState.copy(selectedCharacterId = null, selectedChapter = 0)
    }

    fun completeScenario(scenarioId: String, scores: SkillScores) = viewModelScope.launch {
        repository.completeScenario(scenarioId, scores.total)
        backToInbox()
    }

    fun retryScenario(scenarioId: String, scores: SkillScores) = viewModelScope.launch {
        repository.completeScenario(scenarioId, scores.total)
        uiState = uiState.copy(attempt = uiState.attempt + 1)
    }

    class Factory(private val repository: RTRRepository) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T = RTRViewModel(repository) as T
    }
}

@Composable
fun RTRApp(repository: RTRRepository) {
    val viewModel: RTRViewModel = viewModel(factory = RTRViewModel.Factory(repository))
    val loaded by viewModel.loaded.collectAsStateWithLifecycle()
    val uiState = viewModel.uiState

    MaterialTheme(colorScheme = MaterialTheme.colorScheme.copy(background = Bg, surface = Bg, primary = RTRColors.Purple)) {
        Surface(modifier = Modifier.fillMaxSize(), color = Bg) {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(
                        Brush.verticalGradient(
                            listOf(
                                Color(0xFF11142A),
                                Color(0xFF0C0E16),
                                Bg
                            )
                        )
                    )
            ) {
                val selectedId = uiState.selectedCharacterId
                if (selectedId == null) {
                    InboxScreen(
                        loaded = loaded,
                        onSelect = viewModel::openThread
                    )
                } else {
                    BackHandler { viewModel.backToInbox() }
                    val character = loaded.characters.firstOrNull { it.id == selectedId }
                    val scenarios = loaded.scenariosFor(selectedId)
                    val chapter = minOf(uiState.selectedChapter, maxOf(scenarios.size - 1, 0))
                    if (character != null && scenarios.isNotEmpty()) {
                        key(uiState.attempt) {
                            ChatScreen(
                                character = character,
                                scenario = scenarios[chapter],
                                previousBest = loaded.save.bestIfPlayed(scenarios[chapter].id),
                                onBack = viewModel::backToInbox,
                                onComplete = { viewModel.completeScenario(scenarios[chapter].id, it) },
                                onRetry = { viewModel.retryScenario(scenarios[chapter].id, it) }
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun InboxScreen(
    loaded: RTRLoadedState,
    onSelect: (String, Int) -> Unit
) {
    var replaying by remember { mutableStateOf<Character?>(null) }
    replaying?.let { character ->
        AlertDialog(
            onDismissRequest = { replaying = null },
            containerColor = Color(0xFF1B1E30),
            titleContentColor = TextPrimary,
            textContentColor = Color.White.copy(alpha = 0.8f),
            title = { Text("Play a chapter again") },
            text = {
                Column {
                    Text("Beating your best score earns the difference in XP.")
                    loaded.scenariosFor(character.id).forEachIndexed { index, scenario ->
                        TextButton(onClick = {
                            replaying = null
                            onSelect(character.id, index)
                        }) {
                            Text("Chapter ${index + 1}, best ${loaded.save.bestTotals[scenario.id] ?: 0}", color = TextPrimary)
                        }
                    }
                }
            },
            confirmButton = { TextButton(onClick = { replaying = null }) { Text("Cancel", color = TextPrimary) } }
        )
    }
    Scaffold(containerColor = Color.Transparent, contentWindowInsets = WindowInsets.statusBars) { innerPadding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding),
            contentPadding = WindowInsets.navigationBars.asPaddingValues()
        ) {
            item {
                androidx.compose.foundation.layout.Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(horizontal = 20.dp, vertical = 18.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text("Messages", color = TextPrimary, fontSize = 28.sp, fontWeight = FontWeight.Bold)
                    androidx.compose.foundation.layout.Spacer(Modifier.weight(1f))
                    Text(
                        "${loaded.save.xp} XP",
                        color = RTRColors.Purple,
                        modifier = Modifier
                            .background(RTRColors.Purple.copy(alpha = 0.12f), RoundedCornerShape(999.dp))
                            .border(1.dp, RTRColors.Purple.copy(alpha = 0.18f), RoundedCornerShape(999.dp))
                            .padding(horizontal = 10.dp, vertical = 6.dp),
                        fontWeight = FontWeight.Bold,
                        fontSize = 12.sp
                    )
                }
            }
            items(loaded.characters) { character ->
                val locked = character.requireXP > loaded.save.xp
                val scenarios = loaded.scenariosFor(character.id)
                val completedCount = scenarios.count { loaded.save.completedScenarioIds.contains(it.id) }
                val nextChapter = minOf(completedCount, maxOf(scenarios.size - 1, 0))
                val allDone = completedCount == scenarios.size && scenarios.isNotEmpty()

                InboxRow(
                    character = character,
                    locked = locked,
                    chapterCount = scenarios.size,
                    completedCount = completedCount,
                    allDone = allDone,
                    onClick = {
                        if (!locked) {
                            // Everything here is finished, so ask which chapter to play again.
                            if (allDone && scenarios.size > 1) replaying = character
                            else onSelect(character.id, nextChapter)
                        }
                    }
                )

                HorizontalDivider(color = Border, modifier = Modifier.padding(start = 76.dp))
            }
        }
    }
}

@Composable
private fun InboxRow(
    character: Character,
    locked: Boolean,
    chapterCount: Int,
    completedCount: Int,
    allDone: Boolean,
    onClick: () -> Unit
) {
    androidx.compose.foundation.layout.Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(enabled = !locked, onClick = onClick)
            .padding(horizontal = 20.dp, vertical = 12.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Box(contentAlignment = Alignment.Center) {
            Box(
                modifier = Modifier
                    .size(50.dp)
                    .background(character.avatarColor, CircleShape),
                contentAlignment = Alignment.Center
            ) {
                Text(character.avatarInitial, color = Color.Black, fontWeight = FontWeight.Bold)
            }
            if (locked) {
                Box(
                    modifier = Modifier
                        .size(50.dp)
                        .background(Color.Black.copy(alpha = 0.62f), CircleShape),
                    contentAlignment = Alignment.Center
                ) {
                    Text("L", color = Color.White.copy(alpha = 0.55f), fontWeight = FontWeight.Bold)
                }
            }
            if (allDone && !locked) {
                Box(
                    modifier = Modifier
                        .size(14.dp)
                        .background(RTRColors.Green, CircleShape)
                        .align(Alignment.TopEnd)
                )
            }
        }

        androidx.compose.foundation.layout.Spacer(Modifier.width(12.dp))

        Column(modifier = Modifier.weight(1f)) {
            androidx.compose.foundation.layout.Row(verticalAlignment = Alignment.CenterVertically) {
                Text(character.name, color = if (locked) TextPrimary.copy(alpha = 0.75f) else TextPrimary, fontWeight = FontWeight.SemiBold)
                androidx.compose.foundation.layout.Spacer(Modifier.weight(1f))
                if (!locked && chapterCount > 1) {
                    androidx.compose.foundation.layout.Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                        repeat(chapterCount) { idx ->
                            Box(
                                modifier = Modifier
                                    .width(12.dp)
                                    .height(4.dp)
                                    .background(
                                        if (idx < completedCount) RTRColors.Green.copy(alpha = 0.75f) else Color.White.copy(alpha = 0.15f),
                                        RoundedCornerShape(4.dp)
                                    )
                            )
                        }
                    }
                }
            }

            Text(character.objective, color = if (locked) Color.White.copy(alpha = 0.65f) else RTRColors.Purple.copy(alpha = 0.72f), fontSize = 12.sp, maxLines = 1, overflow = TextOverflow.Ellipsis)
            androidx.compose.foundation.layout.Spacer(Modifier.height(2.dp))
            Text(
                if (locked) "Opens at ${character.requireXP} XP" else character.briefing,
                color = if (locked) Color.White.copy(alpha = 0.75f) else Color.White.copy(alpha = 0.42f),
                fontSize = 12.sp,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}

@Composable
private fun ChatScreen(
    character: Character,
    scenario: Scenario,
    previousBest: Int?,
    onBack: () -> Unit,
    onComplete: (SkillScores) -> Unit,
    onRetry: (SkillScores) -> Unit
) {
    var engine by remember { mutableStateOf(GameEngine(character, scenario)) }

    Column(modifier = Modifier.fillMaxSize()) {
        androidx.compose.foundation.layout.Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 12.dp)
                .padding(top = 38.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text("<", color = RTRColors.Blue, fontSize = 20.sp, modifier = Modifier.clickable(onClick = onBack))
            androidx.compose.foundation.layout.Spacer(Modifier.width(10.dp))
            Box(modifier = Modifier.size(30.dp).background(character.avatarColor, CircleShape), contentAlignment = Alignment.Center) {
                Text(character.avatarInitial, color = Color.Black, fontWeight = FontWeight.Bold, fontSize = 12.sp)
            }
            androidx.compose.foundation.layout.Spacer(Modifier.width(10.dp))
            Column(modifier = Modifier.weight(1f)) {
                Text(character.name, color = TextPrimary, fontWeight = FontWeight.SemiBold)
                Text(character.subtitle, color = TextDim, fontSize = 11.sp)
            }
            Text(
                character.objective.substringBefore(":"),
                color = RTRColors.Purple,
                fontSize = 8.sp,
                fontWeight = FontWeight.Bold,
                modifier = Modifier
                    .background(RTRColors.Purple.copy(alpha = 0.12f), RoundedCornerShape(999.dp))
                    .border(1.dp, RTRColors.Purple.copy(alpha = 0.18f), RoundedCornerShape(999.dp))
                    .padding(horizontal = 8.dp, vertical = 4.dp)
            )
        }

        val listState = rememberLazyListState()
        LaunchedEffect(engine.state.messages.size) {
            val last = engine.state.messages.lastIndex
            if (last >= 0) listState.animateScrollToItem(last)
        }

        LazyColumn(
            state = listState,
            modifier = Modifier.weight(1f),
            contentPadding = androidx.compose.foundation.layout.PaddingValues(vertical = 12.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            items(engine.state.messages, key = { it.id }) { message ->
                MessageBubble(message)
            }
        }

        engine.currentThought()?.let { thought ->
            Text(
                thought,
                color = Color.White.copy(alpha = 0.48f),
                modifier = Modifier
                    .fillMaxWidth()
                    .background(Color.Black.copy(alpha = 0.2f))
                    .padding(horizontal = 16.dp, vertical = 8.dp),
                fontSize = 11.sp
            )
        }

        if (engine.state.isComplete) {
            ResultsBar(
                scores = engine.state.totalScores,
                previousBest = previousBest,
                // Every reply to Mom scores the same, so there is no best to beat.
                hasBestScore = scenario.characterId != "memory_mom",
                onRetry = { onRetry(engine.state.totalScores) },
                onBack = { onComplete(engine.state.totalScores) }
            )
        } else {
            SentenceBuilder(
                engine = engine,
                onPick = { option ->
                    engine.pick(option)
                }
            )
        }
    }
}

@Composable
private fun MessageBubble(message: io.github.moranetz.readtheroom.android.data.ChatMessage) {
    androidx.compose.foundation.layout.Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(horizontal = 12.dp),
        horizontalArrangement = if (message.isPlayer) Arrangement.End else Arrangement.Start
    ) {
        if (message.isAction) {
            Text(
                message.text,
                color = Color.White.copy(alpha = 0.35f),
                fontSize = 12.sp,
                textAlign = TextAlign.Center,
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 6.dp)
            )
        } else {
            Card(
                shape = RoundedCornerShape(18.dp),
                colors = CardDefaults.cardColors(
                    containerColor = if (message.isPlayer) RTRColors.Blue else Color.White.copy(alpha = 0.08f)
                ),
                modifier = Modifier.fillMaxWidth(0.78f)
            ) {
                Column(modifier = Modifier.padding(horizontal = 14.dp, vertical = 10.dp)) {
                    Text(message.text, color = if (message.isPlayer) Color.White else TextPrimary, lineHeight = 20.sp)
                    if (message.vibes.isNotEmpty()) {
                        androidx.compose.foundation.layout.Spacer(Modifier.height(6.dp))
                        Text(message.vibes.joinToString(" • "), color = Color.White.copy(alpha = 0.6f), fontSize = 10.sp)
                    }
                }
            }
        }
    }
}

@Composable
private fun SentenceBuilder(
    engine: GameEngine,
    onPick: (ResponseOption) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(Color.Black.copy(alpha = 0.42f))
    ) {
        androidx.compose.foundation.layout.Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 10.dp),
            horizontalArrangement = Arrangement.Center
        ) {
            ResponseStep.entries.forEachIndexed { index, step ->
                val done = engine.state.picks[step.ordinal] != null
                val active = step == engine.state.step
                androidx.compose.foundation.layout.Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .width(if (active) 22.dp else 8.dp)
                            .height(6.dp)
                            .background(
                                when {
                                    done -> RTRColors.Green.copy(alpha = 0.8f)
                                    active -> RTRColors.Purple.copy(alpha = 0.8f)
                                    else -> Color.White.copy(alpha = 0.1f)
                                },
                                RoundedCornerShape(6.dp)
                            )
                    )
                    if (index < ResponseStep.entries.lastIndex) {
                        Box(
                            modifier = Modifier
                                .width(12.dp)
                                .height(1.dp)
                                .background(if (done) RTRColors.Green.copy(alpha = 0.2f) else Color.White.copy(alpha = 0.06f))
                        )
                    }
                }
            }
        }

        val picks = engine.state.picks.filterNotNull()
        if (picks.isNotEmpty()) {
            Text(
                composeReply(picks),
                color = Color.White.copy(alpha = 0.66f),
                modifier = Modifier
                    .fillMaxWidth()
                    .background(Color.White.copy(alpha = 0.04f))
                    .padding(horizontal = 16.dp, vertical = 8.dp),
                fontSize = 12.sp
            )
            Text(
                "Undo",
                color = Color.White,
                fontSize = 13.sp,
                modifier = Modifier
                    .clickable { engine.takeBack() }
                    .padding(horizontal = 16.dp, vertical = 10.dp)
            )
        }

        Column(
            modifier = Modifier
                .fillMaxWidth()
                .height(216.dp)
                .verticalScroll(rememberScrollState())
                .padding(horizontal = 16.dp, vertical = 8.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            engine.currentOptions().forEach { option ->
                Button(
                    onClick = { onPick(option) },
                    modifier = Modifier.fillMaxWidth(),
                    colors = ButtonDefaults.buttonColors(containerColor = Color.White.copy(alpha = 0.06f), contentColor = TextPrimary),
                    shape = RoundedCornerShape(14.dp)
                ) {
                    androidx.compose.foundation.layout.Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        // No label here: "trap" would give the answer away. It shows once the message is sent.
                        Text(option.text, modifier = Modifier.weight(1f), textAlign = TextAlign.Start)
                    }
                }
            }
        }
    }
}

@Composable
private fun ResultsBar(scores: SkillScores, previousBest: Int?, hasBestScore: Boolean, onRetry: () -> Unit, onBack: () -> Unit) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .background(Color.Black.copy(alpha = 0.52f))
            .padding(vertical = 16.dp, horizontal = 20.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Text("CONVERSATION COMPLETE", color = Color.White.copy(alpha = 0.42f), fontSize = 9.sp, fontWeight = FontWeight.Bold)
        androidx.compose.foundation.layout.Spacer(Modifier.height(12.dp))
        androidx.compose.foundation.layout.Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
            ScoreStat("Charm", scores.charm, RTRColors.Gold)
            ScoreStat("Frame", scores.framing, RTRColors.Purple)
            ScoreStat("Lever", scores.leverage, RTRColors.Red)
            ScoreStat("Empath", scores.empathy, RTRColors.Teal)
            ScoreStat("Time", scores.timing, RTRColors.Blue)
        }
        androidx.compose.foundation.layout.Spacer(Modifier.height(10.dp))
        val total = scores.total
        if (hasBestScore) Text(
            when {
                previousBest == null -> "Total $total"
                total > previousBest -> "Total $total, your best yet (was $previousBest)"
                else -> "Total $total. Your best is $previousBest"
            },
            color = Color.White.copy(alpha = 0.75f),
            fontSize = 13.sp
        )
        androidx.compose.foundation.layout.Spacer(Modifier.height(12.dp))
        OutlinedButton(onClick = onRetry, modifier = Modifier.fillMaxWidth(), shape = RoundedCornerShape(999.dp)) {
            Text(if (hasBestScore) "Try again" else "Say something else", color = Color.White, modifier = Modifier.padding(vertical = 4.dp))
        }
        androidx.compose.foundation.layout.Spacer(Modifier.height(8.dp))
        Button(
            onClick = onBack,
            modifier = Modifier.fillMaxWidth(),
            shape = RoundedCornerShape(999.dp),
            colors = ButtonDefaults.buttonColors(containerColor = RTRColors.Purple.copy(alpha = 0.42f), contentColor = Color.White)
        ) {
            Text("Back to Inbox", modifier = Modifier.padding(vertical = 4.dp))
        }
    }
}

@Composable
private fun ScoreStat(label: String, value: Int, color: Color) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text("$value", color = color, fontWeight = FontWeight.Bold, fontSize = 18.sp)
        Text(label, color = Color.White.copy(alpha = 0.36f), fontSize = 8.sp, fontWeight = FontWeight.Bold)
    }
}
