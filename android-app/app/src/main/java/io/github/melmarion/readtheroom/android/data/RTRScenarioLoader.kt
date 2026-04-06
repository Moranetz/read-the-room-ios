package io.github.melmarion.readtheroom.android.data

import android.content.Context
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonElement
import kotlinx.serialization.json.JsonNull
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.intOrNull
import kotlinx.serialization.json.jsonArray
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive

class RTRScenarioLoader(context: Context) {
    private val json = Json { ignoreUnknownKeys = true }
    private val scenarios: List<Scenario>

    init {
        val assetFiles = context.assets.list("scenarios").orEmpty().sorted()
        scenarios = assetFiles.mapNotNull { name ->
            runCatching {
                val raw = context.assets.open("scenarios/$name").bufferedReader().use { it.readText() }
                parseScenario(json.parseToJsonElement(raw).jsonObject)
            }.getOrNull()
        }
    }

    fun all(): List<Scenario> = scenarios

    private fun parseScenario(root: JsonObject): Scenario {
        val history = root["conversationHistory"]?.jsonArray?.map { message ->
            val obj = message.jsonObject
            HistoryMessage(
                speaker = obj.string("speaker"),
                text = obj.string("text")
            )
        }.orEmpty()

        return Scenario(
            id = root.string("id"),
            characterId = root.string("characterId"),
            firstMessage = root.optionalString("firstMessage"),
            firstAction = root.optionalString("firstAction"),
            conversationHistory = history,
            nodes = root["nodes"]?.jsonArray?.map { parseNode(it.jsonObject) }.orEmpty()
        )
    }

    private fun parseNode(node: JsonObject): ConversationNode = ConversationNode(
        npcMessage = node.optionalString("npcMessage"),
        npcAction = node.optionalString("npcAction"),
        thought = node.optionalString("thought"),
        innerState = node.optionalString("innerState"),
        branchMessages = node["branchMessages"]?.jsonObject?.mapValues { it.value.jsonPrimitive.content }.orEmpty(),
        opening = parseOptions(node["opening"]),
        middle = parseOptions(node["middle"]),
        ending = parseOptions(node["ending"])
    )

    private fun parseOptions(element: JsonElement?): List<ResponseOption> =
        element?.jsonArray?.map { option ->
            val obj = option.jsonObject
            ResponseOption(
                text = obj.string("text"),
                vibe = obj.string("vibe"),
                scores = parseScores(obj["scores"]?.jsonObject ?: JsonObject(emptyMap())),
                technique = obj.optionalString("technique"),
                npcInnerReaction = obj.optionalString("npcInnerReaction"),
                tone = obj.optionalString("tone"),
                combosWith = obj["combosWith"]?.jsonArray?.map { it.jsonPrimitive.content }.orEmpty()
            )
        }.orEmpty()

    private fun parseScores(obj: JsonObject): SkillScores = SkillScores(
        charm = obj.int("charm"),
        framing = obj.int("framing"),
        leverage = obj.int("leverage"),
        empathy = obj.int("empathy"),
        timing = obj.int("timing")
    )

    private fun JsonObject.string(key: String): String = this[key]?.jsonPrimitive?.content ?: ""
    private fun JsonObject.optionalString(key: String): String? = this[key]?.let { if (it is JsonNull) null else it.jsonPrimitive.content }
    private fun JsonObject.int(key: String): Int = this[key]?.jsonPrimitive?.intOrNull ?: 0
}
