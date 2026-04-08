//
//  URLQueryItemArrayConvertibleMacro.swift
//  OmniMacros
//
//  Created by 赵家辉 on 2026/4/9.
//

import SwiftSyntax
import SwiftSyntaxMacros
import SwiftDiagnostics
import SwiftCompilerPlugin
//import Foundation

@main
struct URLQueryItemArrayConvertibleMacro: CompilerPlugin, ExtensionMacro{
	struct ErrorMessage: DiagnosticMessage, Error{
		var diagnosticID: SwiftDiagnostics.MessageID { .init(domain: "a", id: "b") }
		var severity: SwiftDiagnostics.DiagnosticSeverity { .error }
		var message: String
	}
	public static func expansion(
		of node: AttributeSyntax,
		attachedTo declaration: some DeclGroupSyntax,
		providingExtensionsOf type: some TypeSyntaxProtocol,
		conformingTo protocols: [TypeSyntax],
		in context: some MacroExpansionContext
	) throws -> [ExtensionDeclSyntax] {


		// Check Declaration Type
		guard let decl = declaration.as(StructDeclSyntax.self)?.memberBlock ?? declaration.as(ClassDeclSyntax.self)?.memberBlock, let declName = declaration.as(StructDeclSyntax.self)?.name.text ?? declaration.as(ClassDeclSyntax.self)?.name.text else {
			context.diagnose(
				Diagnostic(
					node: Syntax(declaration),
					message: ErrorMessage(message: "This macro cannot be attached to types other than 'struct' or 'class'" ),
				)
			)
			return []
		}
		var storedProperties: [PatternBindingSyntax] = []

	check:
		for member in decl.members {
			guard let varDecl = member.decl.as(VariableDeclSyntax.self) else { continue }
			for binding in varDecl.bindings {

				// Check If Is Stored Property
				if case .accessors(let acc) = binding.accessorBlock?.accessors{
					let accessors = acc.children(viewMode: .all).map{ $0.as(AccessorDeclSyntax.self)!.accessorSpecifier.text }
					if !accessors.contains(where: { ["willSet", "didSet"].contains($0) }) { continue check }
				} else if case .getter = binding.accessorBlock?.accessors{
					continue check
				}
				storedProperties.append(binding)

				// No Type
				guard let typeSyntax = binding.typeAnnotation?.type else {
					context.diagnose(
						Diagnostic(
							node: Syntax(binding),
							message: ErrorMessage(message: "Variables must have explicit type 'String' or String?" ),
						)
					)
					return []
				}

				// Check Type
				if let simple = typeSyntax.as(IdentifierTypeSyntax.self), simple.name.text == "String" { continue } // String
				else if let optional = typeSyntax.as(OptionalTypeSyntax.self), let wrapped = optional.wrappedType.as(IdentifierTypeSyntax.self), wrapped.name.text == "String" { continue }
				context.diagnose(
					Diagnostic(
						node: Syntax(typeSyntax),
						message: ErrorMessage(message: "All variables must have type 'String' or 'String?'"),
					)
				)
				return []
			}
		}
		let queryItems = storedProperties.compactMap{ member -> String? in
			guard let id = member.pattern.as(IdentifierPatternSyntax.self)?.identifier.text else { return nil }
			return "URLQueryItem(name: \"\(id)\", value: \(id))"
		}
		let structExt = """
			extension \(declName): URLQueryItemArrayConvertible {
				var toQueryItems: [URLQueryItem] {
					[
						\(queryItems.joined(separator: ",\n"))
					]
				}
			}
		"""
		return [
			try ExtensionDeclSyntax(.init(stringLiteral: structExt))
		]
	}
	let providingMacros: [Macro.Type] = [
		URLQueryItemArrayConvertibleMacro.self,
	]
}
