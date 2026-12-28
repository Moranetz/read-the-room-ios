package io.github.moranetz.readtheroom.android.data

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.graphics.Color
import kotlinx.serialization.Serializable
import java.util.UUID

data class Big5(
    val openness: Double,
    val conscientiousness: Double,
    val extraversion: Double,
    val agreeableness: Double,
    val neuroticism: Double
)

enum class AttachmentStyle { Secure, AnxiousPreoccupied, DismissiveAvoidant, FearfulAvoidant }

data class Character(
    val id: String,
    val name: String,
    val subtitle: String,
    val avatarInitial: String,
    val avatarColor: Color,
    val objective: String,
    val briefing: String,
    val requireXP: Int,
    val attachment: AttachmentStyle,
    val big5: Big5,
    val defenses: List<String>,
    val vulnerabilities: List<String>,
    val initialMood: String? = null
)

data class SkillScores(
    val charm: Int = 0,
    val framing: Int = 0,
    val leverage: Int = 0,
    val empathy: Int = 0,
    val timing: Int = 0
) {
    val total: Int get() = charm + framing + leverage + empathy + timing

    operator fun plus(other: SkillScores): SkillScores = SkillScores(
        charm = charm + other.charm,
        framing = framing + other.framing,
        leverage = leverage + other.leverage,
        empathy = empathy + other.empathy,
        timing = timing + other.timing
    )

    companion object {
        val Zero = SkillScores()
    }
}

data class ResponseOption(
    val text: String,
    val vibe: String,
    val scores: SkillScores,
    val technique: String? = null,
    val npcInnerReaction: String? = null,
    val tone: String? = null,
    val combosWith: List<String> = emptyList()
) {
    val id: String = UUID.randomUUID().toString()
}

data class HistoryMessage(val speaker: String, val text: String)

data class ConversationNode(
    val npcMessage: String? = null,
    val npcAction: String? = null,
    val thought: String? = null,
    val innerState: String? = null,
    val branchMessages: Map<String, String> = emptyMap(),
    val opening: List<ResponseOption>,
    val middle: List<ResponseOption>,
    val ending: List<ResponseOption>
) {
    fun messageForTone(tone: String): String? = branchMessages[tone] ?: branchMessages["warm"] ?: branchMessages.values.firstOrNull() ?: npcMessage
}

data class Scenario(
    val id: String,
    val characterId: String,
    val firstMessage: String? = null,
    val firstAction: String? = null,
    val conversationHistory: List<HistoryMessage> = emptyList(),
    val nodes: List<ConversationNode>
)

enum class ResponseStep(val label: String) {
    Opening("OPEN"), Middle("BUILD"), Ending("CLOSE");

    fun next(): ResponseStep? = when (this) {
        Opening -> Middle
        Middle -> Ending
        Ending -> null
    }
}

data class ChatMessage(
    val text: String,
    val isPlayer: Boolean,
    val vibes: List<String> = emptyList(),
    val technique: String? = null,
    val innerReaction: String? = null,
    val isAction: Boolean = false,
    val id: String = UUID.randomUUID().toString()
)

data class GameState(
    val currentNodeIndex: Int = 0,
    val step: ResponseStep = ResponseStep.Opening,
    val picks: List<ResponseOption?> = listOf(null, null, null),
    val messages: List<ChatMessage> = emptyList(),
    val totalScores: SkillScores = SkillScores.Zero,
    val dominantTone: String = "neutral",
    val comboCount: Int = 0,
    val isComplete: Boolean = false
)

class GameEngine(
    val character: Character,
    source: Scenario
) {
    /** The strongest reply is usually written first, so each conversation shows its replies in a new order. */
    val scenario: Scenario = source.copy(
        nodes = source.nodes.map {
            it.copy(opening = it.opening.shuffled(), middle = it.middle.shuffled(), ending = it.ending.shuffled())
        }
    )

    /** Watched by the screen, so every pick and reply redraws it. */
    var state by mutableStateOf(GameState(messages = seedMessages()))
        private set

    private fun seedMessages(): List<ChatMessage> {
        val seeded = mutableListOf<ChatMessage>()
        scenario.conversationHistory.forEach { history ->
            seeded += ChatMessage(text = history.text, isPlayer = history.speaker.equals("you", ignoreCase = true))
        }
        scenario.firstAction?.let { seeded += ChatMessage(text = it, isPlayer = false, isAction = true) }
        // Some histories already end on the opening line; don't say it twice.
        scenario.firstMessage
            ?.takeIf { it != seeded.lastOrNull()?.text }
            ?.let { seeded += ChatMessage(text = it, isPlayer = false) }
        return seeded
    }

    private val currentNode: ConversationNode?
        get() = scenario.nodes.getOrNull(state.currentNodeIndex)

    fun currentOptions(): List<ResponseOption> = when (state.step) {
        ResponseStep.Opening -> currentNode?.opening.orEmpty()
        ResponseStep.Middle -> currentNode?.middle.orEmpty()
        ResponseStep.Ending -> currentNode?.ending.orEmpty()
    }

    fun currentThought(): String? = if (!state.isComplete) currentNode?.thought else null

    /** The game as it was before each piece of the message being written. */
    private val before = mutableListOf<GameState>()

    /** Take back the last piece, with its points. Once a message is sent it stays sent. */
    fun takeBack() {
        before.removeLastOrNull()?.let { state = it }
    }

    fun pick(option: ResponseOption) {
        before.add(state)
        val updatedPicks = state.picks.toMutableList().also { it[state.step.ordinal] = option }
        val updatedScores = state.totalScores + option.scores
        val comboGain = updatedPicks.filterNotNull().count { prior -> option.combosWith.contains(prior.text) }
        val nextStep = state.step.next()

        state = state.copy(
            picks = updatedPicks,
            totalScores = updatedScores,
            comboCount = state.comboCount + comboGain,
            step = nextStep ?: state.step
        )

        if (nextStep == null) sendMessage()
    }

    private fun sendMessage() {
        before.clear()
        val picks = state.picks.filterNotNull()
        val composed = composeReply(picks)
        val vibes = picks.map { it.vibe }
        val techniques = picks.mapNotNull { it.technique }
        val innerReaction = picks.lastOrNull()?.npcInnerReaction
        val tones = picks.mapNotNull { it.tone }
        val dominantTone = tones.groupingBy { it }.eachCount().maxByOrNull { it.value }?.key ?: state.dominantTone

        val nextIndex = state.currentNodeIndex + 1
        val nextNode = scenario.nodes.getOrNull(nextIndex)
        val updatedMessages = buildList {
            addAll(state.messages)
            add(ChatMessage(text = composed, isPlayer = true, vibes = vibes, technique = techniques.firstOrNull()))
            if (nextNode != null) {
                nextNode.npcAction?.let { add(ChatMessage(text = it, isPlayer = false, isAction = true)) }
                nextNode.messageForTone(dominantTone)?.let { add(ChatMessage(text = it, isPlayer = false, innerReaction = innerReaction)) }
            }
        }

        state = state.copy(
            currentNodeIndex = nextIndex,
            step = ResponseStep.Opening,
            picks = listOf(null, null, null),
            messages = updatedMessages,
            dominantTone = dominantTone,
            isComplete = nextNode == null
        )
    }
}

@Serializable
data class RTRSaveState(
    val xp: Int = 0,
    val completedScenarioIds: List<String> = emptyList(),
    val bestTotals: Map<String, Int> = emptyMap()
) {
    /** Null until the chapter has been finished once. */
    fun bestIfPlayed(scenarioId: String): Int? =
        if (scenarioId in completedScenarioIds) bestTotals[scenarioId] ?: 0 else null
}

object RTRColors {
    val Blue = Color(0xFF0A84FF)
    val Purple = Color(0xFFBF5AF2)
    val Teal = Color(0xFF5ED4C8)
    val Red = Color(0xFFFF453A)
    val Green = Color(0xFF43E97B)
    val Gold = Color(0xFFFFD700)

    fun vibeColor(vibe: String): Color = when (vibe.lowercase()) {
        "warm" -> Green
        "sharp" -> Purple
        "vulnerable" -> Blue
        "bold" -> Gold
        "calculated" -> Teal
        "trap" -> Red
        "weak" -> Color.White.copy(alpha = 0.3f)
        else -> Color.White.copy(alpha = 0.45f)
    }
}

/**
 * The pieces as one message. A capitalised piece starts a sentence, so the one before it gets a full stop.
 * So does a trap line, which is always a whole statement.
 */
fun composeReply(picks: List<ResponseOption>): String {
    var message = ""
    picks.forEachIndexed { i, pick ->
        if (message.isEmpty()) {
            message = pick.text
        } else {
            val whole = pick.text.firstOrNull()?.isUpperCase() == true ||
                (!pick.text.startsWith("[") && (pick.vibe == "trap" || picks[i - 1].vibe == "trap"))
            message += (if (whole && message.last().isLetterOrDigit()) ". " else " ") + pick.text
        }
    }
    return message
}
