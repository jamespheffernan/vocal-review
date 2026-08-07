import Foundation
import PithCore
import PithIntegrations

public struct OpenRouterProviderOptions: Sendable {
  public var editRequestPolicy: OpenRouterRequestPolicy
  public var spokenSupportedParameters: Set<String>?
  public var editSupportedParameters: Set<String>?
  public var editReasoningSupportedEfforts: Set<String>?
  public var exemplarCount: Int?

  public init(
    editRequestPolicy: OpenRouterRequestPolicy = .defaultEdit,
    spokenSupportedParameters: Set<String>? = nil,
    editSupportedParameters: Set<String>? = nil,
    editReasoningSupportedEfforts: Set<String>? = nil,
    exemplarCount: Int? = nil
  ) {
    self.editRequestPolicy = editRequestPolicy
    self.spokenSupportedParameters = spokenSupportedParameters
    self.editSupportedParameters = editSupportedParameters
    self.editReasoningSupportedEfforts = editReasoningSupportedEfforts
    self.exemplarCount = exemplarCount
  }
}

public struct BrainProviderFactory: Sendable {
  private let credentialStore: any CredentialStore
  private let openRouterOptions: OpenRouterProviderOptions?

  public init(
    credentialStore: any CredentialStore = EnvironmentCredentialStore(),
    openRouterOptions: OpenRouterProviderOptions? = nil
  ) {
    self.credentialStore = credentialStore
    self.openRouterOptions = openRouterOptions
  }

  public func makeBrain(profile: RuntimeProfile) async throws -> any CoachBrain {
    let providerID = profile.spokenBrain.providerID
    guard providerID == profile.editBrain.providerID else {
      throw BrainProviderFactoryError.splitProviderUnsupported(
        spokenProviderID: profile.spokenBrain.providerID,
        editProviderID: profile.editBrain.providerID
      )
    }

    switch providerID {
    case ProviderID.fixture:
      return FixtureCoachBrain()
    case ProviderID.codexAppServer:
      return CodexAppServerBrain(
        configuration: .init(
          model: profile.spokenBrain.modelID ?? "gpt-5.5",
          timeout: .milliseconds(Int64((profile.timeoutSeconds * 1000).rounded(.up)))
        )
      )
    case ProviderID.openRouter:
      let apiKey = try await requiredCredential("OPENROUTER_API_KEY")
      return OpenRouterCoachBrain(
        configuration: .init(
          apiKey: apiKey,
          spokenModel: profile.spokenBrain.modelID ?? "z-ai/glm-5.2",
          editModel: profile.editBrain.modelID ?? profile.spokenBrain.modelID ?? "z-ai/glm-5.2",
          timeoutSeconds: profile.timeoutSeconds,
          editRequestPolicy: openRouterOptions?.editRequestPolicy ?? .defaultEdit,
          spokenSupportedParameters: openRouterOptions?.spokenSupportedParameters,
          editSupportedParameters: openRouterOptions?.editSupportedParameters,
          editReasoningSupportedEfforts: openRouterOptions?.editReasoningSupportedEfforts,
          exemplarCount: openRouterOptions?.exemplarCount ?? OpenRouterCoachBrain.Configuration.environmentExemplarCount()
        )
      )
    case ProviderID.openAIResponses:
      let apiKey = try await requiredCredential("OPENAI_API_KEY")
      return OpenAIResponsesBrain(
        configuration: .init(
          apiKey: apiKey,
          model: profile.spokenBrain.modelID ?? "gpt-5.2"
        )
      )
    case ProviderID.openAIRealtime:
      let apiKey = try await requiredCredential("OPENAI_API_KEY")
      return OpenAIRealtimeCoachBrain(
        configuration: .init(
          apiKey: apiKey,
          model: profile.spokenBrain.modelID ?? "gpt-realtime-2",
          timeoutSeconds: profile.timeoutSeconds
        )
      )
    default:
      throw BrainProviderFactoryError.unsupportedProvider(providerID)
    }
  }

  private func requiredCredential(_ name: String) async throws -> String {
    guard let value = try await credentialStore.credential(named: name), !value.isEmpty else {
      throw CredentialStoreError.missingCredential(name)
    }
    return value
  }
}

public enum BrainProviderFactoryError: Error, Equatable, LocalizedError {
  case unsupportedProvider(String)
  case splitProviderUnsupported(spokenProviderID: String, editProviderID: String)

  public var errorDescription: String? {
    switch self {
    case .unsupportedProvider(let providerID):
      "Unsupported Pith brain provider: \(providerID)."
    case .splitProviderUnsupported(let spokenProviderID, let editProviderID):
      "Split brain providers are not supported yet: \(spokenProviderID) and \(editProviderID)."
    }
  }
}

public struct FixtureCoachBrain: LLMBrain {
  public init() {}

  public func submitTurn(_ context: TurnContextEnvelope) async throws -> SubmitTurnResult {
    let utterance = context.utterance.lowercased()
    if utterance.contains("scratch") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .retract, targetRef: context.stagedBuffer.last?.ref, confidence: 0.95)
        ],
        flowSignal: .stay,
        spokenReply: "Retracted that staged change.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("on hold") || utterance.contains("hold") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .setProjectStatus, targetRef: context.focus.project?.ref, status: .onHold, confidence: 0.9),
          OperationProposal(op: .setDeferDate, targetRef: context.focus.project?.ref, date: Date(timeIntervalSince1970: 1_802_563_200), confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged the hold and defer date.",
        clarifyingQuestion: nil
      )
    }
    if utterance.trimmingCharacters(in: .whitespacesAndNewlines) == "next" {
      return SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Moving on.",
        clarifyingQuestion: nil
      )
    }
    if utterance.hasPrefix("looking into") || utterance.hasPrefix("investigating") {
      return SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "What's the next concrete action?",
        clarifyingQuestion: "What's the next concrete action?"
      )
    }
    if utterance == "this belongs with the existing redacted august trip project." {
      return SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "That likely belongs in the redacted August trip project. What exactly needs booking?",
        clarifyingQuestion: "What exactly needs booking?"
      )
    }
    if utterance.contains("book the redacted travel leg") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .processInboxItem,
            targetRef: context.focus.tasks.first?.ref,
            destinationRef: context.routingDestinations.first?.ref,
            title: "Book the redacted travel leg for the August trip",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Staged that under the redacted August trip project.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("project called redacted framed-photo plan"),
       utterance.contains("look up the photo size") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createProject,
            targetRef: context.focus.tasks.first?.ref,
            title: "Redacted framed-photo plan",
            confidence: 0.9
          ),
          OperationProposal(
            op: .createNextAction,
            title: "Look up the photo size",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Project and first action are staged.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("project called redacted gift plan"),
       utterance.contains("first action is open the retailer site") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createProject,
            targetRef: context.focus.tasks.first?.ref,
            title: "Redacted gift plan",
            confidence: 0.9
          ),
          OperationProposal(
            op: .createNextAction,
            title: "Open the retailer site",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Project and first action are staged.",
        clarifyingQuestion: nil
      )
    }
    if utterance == "this is a project." || utterance == "this is a project" {
      return SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "Okay, we can treat it as a project. What does done look like?",
        clarifyingQuestion: "What does done look like?"
      )
    }
    if utterance == "i've replaced all the worn items with clean new ones." {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: context.focus.tasks.first?.ref, confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "Staged marking that complete.",
        clarifyingQuestion: nil
      )
    }
    if utterance == "this is just a single action, so put it on the single actions list." {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .processInboxItem,
            targetRef: context.focus.tasks.first?.ref,
            destinationRef: context.routingDestinations.first?.ref,
            title: "Redacted app update",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Staged it to Single Actions.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("folders are organized") {
      return SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "Good outcome. What is the first physical step?",
        clarifyingQuestion: "What is the first physical step?"
      )
    }
    if utterance == "decide what the categories should be." {
      return SubmitTurnResult(
        operations: [],
        flowSignal: .clarify,
        spokenReply: "Decide is still internal. Where will you draft or compare the categories first?",
        clarifyingQuestion: "Where will you draft or compare the categories first?"
      )
    }
    if utterance.contains("research project folder categories") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createProject,
            targetRef: context.focus.tasks.first?.ref,
            title: "Redacted folder cleanup",
            confidence: 0.9
          ),
          OperationProposal(
            op: .createNextAction,
            title: "Research project folder categories on the GTD website",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Project and first action are staged.",
        clarifyingQuestion: nil
      )
    }
    if utterance == "this export setup task is complete." {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: context.focus.tasks.first?.ref, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged the completion. What is the ongoing verification action?",
        clarifyingQuestion: "What is the ongoing verification action?"
      )
    }
    if utterance == "verify the automation is updating every day." {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: context.focus.project?.ref,
            title: "Verify the automation is updating every day",
            tags: ["Tools : Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that verification action.",
        clarifyingQuestion: nil
      )
    }
    if utterance == "i completed it. i guess the action for today is..." {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: context.focus.tasks.first?.ref, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged marking that done. What is the new action for today?",
        clarifyingQuestion: "What is the new action for today?"
      )
    }
    if utterance == "review the plan from the agent and approve it." {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createNextAction,
            targetRef: context.focus.project?.ref,
            title: "Review the plan from the agent and approve it",
            tags: ["Tools : Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that review-and-approve action.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("whatever i want") {
      return SubmitTurnResult(
        operations: [],
        flowSignal: .stay,
        spokenReply: "Lowest-friction move: choose the first contact source.",
        clarifyingQuestion: "Should this action be Search Contacts for the redacted number?"
      )
    }
    if utterance == "sure." {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .updateTaskTitle,
            targetRef: context.focus.tasks.first?.ref,
            title: "Search Contacts for the redacted number",
            tags: ["Tools : Computer"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that update.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("look up flights and send options to the redacted traveler") && utterance.contains("due today") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .updateTaskTitle,
            targetRef: context.focus.tasks.first?.ref,
            title: "Look up flights and send options to the redacted traveler",
            tags: ["Tools : Computer"],
            confidence: 0.9
          ),
          OperationProposal(
            op: .setDueDate,
            targetRef: context.focus.tasks.first?.ref,
            date: Date(),
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that flight-options action and made it due today.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("waiting on a reply from the accountant") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: context.focus.tasks.first?.ref, confidence: 0.9),
          OperationProposal(
            op: .addWaitingFor,
            targetRef: context.focus.project?.ref,
            title: "Waiting on reply from the accountant",
            tags: ["Waiting on : Reply"],
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Staged that waiting-for action.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("due today") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .setDueDate, targetRef: context.focus.tasks.first?.ref, date: Date(), confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Staged the due date.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("action is complete") && utterance.contains("project is as well") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markTaskDone, targetRef: context.focus.tasks.first?.ref, confidence: 0.9),
          OperationProposal(
            op: .setProjectStatus,
            targetRef: context.focus.project?.ref,
            status: .done,
            needsConfirmation: true,
            confidence: 0.9
          )
        ],
        flowSignal: .stay,
        spokenReply: "Ready to close the project as done.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("get rid of the other open actions") || utterance.contains("delete them all") {
      return SubmitTurnResult(
        operations: context.focus.tasks.map { task in
          OperationProposal(op: .dropTask, targetRef: task.ref, needsConfirmation: true, confidence: 0.9)
        },
        flowSignal: .stay,
        spokenReply: "Ready to drop those actions.",
        clarifyingQuestion: nil
      )
    }
    if utterance == "yes." || utterance == "yes" {
      let pendingRefs = context.pendingConfirmations.map(\.ref)
      if !pendingRefs.isEmpty {
        return SubmitTurnResult(
          operations: pendingRefs.map { ref in
            OperationProposal(op: .confirmPending, targetRef: ref, confidence: 0.95)
          },
          flowSignal: .stay,
          spokenReply: "Confirmed the pending changes.",
          clarifyingQuestion: nil
        )
      }
    }
    if utterance == "drop it." || utterance == "drop it" {
      // Mid-correction vacillation ("someday I think" -> "drop it" -> "no, someday"): the model reads
      // this as tentative and confirms the drop (needsConfirmation), so the pending-correction flow holds.
      if let pendingRef = context.pendingConfirmations.last?.ref {
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .declinePending, targetRef: pendingRef, confidence: 0.95),
            OperationProposal(op: .dropTask, targetRef: context.focus.tasks.first?.ref, needsConfirmation: true, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Ready to drop that instead.",
          clarifyingQuestion: nil
        )
      }
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .retract, targetRef: context.stagedBuffer.last?.ref, confidence: 0.95),
          OperationProposal(op: .dropTask, targetRef: context.focus.tasks.first?.ref, needsConfirmation: true, confidence: 0.9)
        ],
        flowSignal: .stay,
        spokenReply: "Ready to drop that instead.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("someday") || utterance.contains("maybe list") {
      if utterance.contains("no, i mean") || utterance.contains("no i mean") || utterance.contains("actually") {
        if let pendingRef = context.pendingConfirmations.last?.ref {
          return SubmitTurnResult(
            operations: [
              OperationProposal(op: .declinePending, targetRef: pendingRef, confidence: 0.95),
              OperationProposal(op: .moveToSomeday, targetRef: context.focus.tasks.first?.ref, confidence: 0.9)
            ],
            flowSignal: .stay,
            spokenReply: "Ready to move that to Someday/Maybe instead.",
            clarifyingQuestion: nil
          )
        }
        return SubmitTurnResult(
          operations: [
            OperationProposal(op: .retract, targetRef: context.stagedBuffer.last?.ref, confidence: 0.95),
            OperationProposal(op: .moveToSomeday, targetRef: context.focus.tasks.first?.ref, confidence: 0.9)
          ],
          flowSignal: .stay,
          spokenReply: "Ready to move that to Someday/Maybe instead.",
          clarifyingQuestion: nil
        )
      }
      let flowSignal: FlowSignal = utterance.contains("i think") ? .stay : .advance
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .moveToSomeday,
            targetRef: context.focus.project?.ref ?? context.focus.tasks.first?.ref,
            confidence: 0.9
          )
        ],
        flowSignal: flowSignal,
        spokenReply: "Ready to move this to Someday/Maybe.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("mark reviewed") || utterance == "move on" {
      return SubmitTurnResult(
        operations: [
          OperationProposal(op: .markProjectReviewed, targetRef: context.focus.project?.ref, confidence: 0.9)
        ],
        flowSignal: .advance,
        spokenReply: "Moving on.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("project called redacted framed-photo plan") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createProject,
            targetRef: context.focus.tasks.first?.ref,
            title: "Redacted framed-photo plan",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Staged that project.",
        clarifyingQuestion: nil
      )
    }
    if utterance.contains("project called redacted gift plan") {
      return SubmitTurnResult(
        operations: [
          OperationProposal(
            op: .createProject,
            targetRef: context.focus.tasks.first?.ref,
            title: "Redacted gift plan",
            confidence: 0.9
          )
        ],
        flowSignal: .advance,
        spokenReply: "Staged that project.",
        clarifyingQuestion: nil
      )
    }
    let actionTitle: String
    if utterance.contains("installed app") {
      actionTitle = "Call the installed app from Applications"
    } else {
      actionTitle = "Call the plumber"
    }
    return SubmitTurnResult(
      operations: [
        OperationProposal(op: .createNextAction, targetRef: context.focus.project?.ref, title: actionTitle, confidence: 0.9),
        OperationProposal(op: .markTaskDone, targetRef: context.focus.tasks.first?.ref, confidence: 0.9)
      ],
      flowSignal: .stay,
      spokenReply: "Staged those changes.",
      clarifyingQuestion: nil
    )
  }
}
