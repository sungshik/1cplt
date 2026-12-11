import * as vscode from 'vscode';
import { ParameterizedLanguageServer, LanguageParameter, VSCodeFileSystemInRascal } from '@usethesource/rascal-vscode-dsl-lsp-server';

export function activate(context: vscode.ExtensionContext) {
	const jars = `${context.extensionUri.path.replace(/ /, '%20')}/dist/jars`;

	const icplt = `|jar+file://${jars}/1cplt.jar!|`;
	const rascal = `|jar://${jars}/rascal.jar|`;
	const rascalLsp = `|jar://${jars}/rascal-lsp.jar|`;

	const language = <LanguageParameter>{
		pathConfig: `pathConfig(srcs=[${icplt}], libs=[${rascal}, ${rascalLsp}])`,
		name: "1CPLT",
		extensions: ["1cp"],
		mainModule: "icplt::core::prog::IDE",
		mainFunction: "languageContributor"
	};

	const vfsOutputChannel = vscode.window.createOutputChannel("1CPLT: VFS", {log: true});

	const vfs = new VSCodeFileSystemInRascal(false, vfsOutputChannel);

	const server = new ParameterizedLanguageServer(
		context,
		vfs,
		context.asAbsolutePath('./dist/jars'),
		true,
		"parametric-rascalmpl",
		"1CPLT: Client/Server",
		language);

	context.subscriptions.push(vfsOutputChannel, vfs, server);
}

export function deactivate() {}
