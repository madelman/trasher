//
//  main.swift
//  Trasher
//
//  Created by Sacha Fuentes on 25/2/26.
//

import Foundation

struct Options {
    var recursive = false
    var verbose = false
    var showHelp = false
}

enum ParseError: Error {
    case missingOperand
    case unsupportedOption(String)
}

struct StandardError: TextOutputStream {
    mutating func write(_ string: String) {
        FileHandle.standardError.write(Data(string.utf8))
    }
}

struct StandardOutput: TextOutputStream {
    mutating func write(_ string: String) {
        FileHandle.standardOutput.write(Data(string.utf8))
    }
}

func printHelp<T: TextOutputStream>(to stream: inout T) {
    let text = """
    trasher - safe rm replacement that moves files and directories to Trash.

    Usage:
      trasher [options] file ...

    Options:
      -r, -R  recurse into directories (required for directory operands)
      -v      print each path after it is moved to Trash
      -h      show this help text and exit
      -i      accepted for compatibility; no effect
      -I      accepted for compatibility; no effect
      -f      accepted for compatibility; no effect
      --      stop option parsing
    """
    print(text, to: &stream)
}

func parseArguments(_ argv: [String]) throws -> (Options, [String]) {
    var options = Options()
    var paths: [String] = []
    var parsingOptions = true

    for argument in argv.dropFirst() {
        if parsingOptions && argument == "--" {
            parsingOptions = false
            continue
        }

        if parsingOptions && argument.hasPrefix("--") {
            throw ParseError.unsupportedOption(argument)
        }

        if parsingOptions && argument.hasPrefix("-") && argument != "-" {
            for flag in argument.dropFirst() {
                switch flag {
                case "r", "R":
                    options.recursive = true
                case "v":
                    options.verbose = true
                case "h":
                    options.showHelp = true
                case "i", "I", "f":
                    continue
                default:
                    throw ParseError.unsupportedOption("-\(flag)")
                }
            }
            continue
        }

        paths.append(argument)
    }

    return (options, paths)
}

func run(options: Options, paths: [String], fileManager: FileManager = .default) -> Int32 {
    var hadFailures = false
    var stderr = StandardError()

    for path in paths {
        let url = URL(fileURLWithPath: path)

        let attributes: [FileAttributeKey: Any]
        do {
            attributes = try fileManager.attributesOfItem(atPath: url.path)
        } catch {
            print("trasher: \(path): No such file or directory", to: &stderr)
            hadFailures = true
            continue
        }

        let fileType = attributes[.type] as? FileAttributeType
        let isDirectory = fileType == .typeDirectory

        if isDirectory && !options.recursive {
            print("trasher: \(path): Is a directory", to: &stderr)
            hadFailures = true
            continue
        }

        do {
            var resultingURL: NSURL?
            try fileManager.trashItem(at: url, resultingItemURL: &resultingURL)
            if options.verbose {
                print("trashed '\(path)'")
            }
        } catch {
            print("trasher: \(path): \(error.localizedDescription)", to: &stderr)
            hadFailures = true
        }
    }

    return hadFailures ? 1 : 0
}

func printUsageError(_ error: ParseError) -> Never {
    var stderr = StandardError()
    switch error {
    case .missingOperand:
        print("trasher: missing operand", to: &stderr)
    case let .unsupportedOption(option):
        print("trasher: unsupported option '\(option)'", to: &stderr)
    }
    print("Try 'trasher -h' for more information.", to: &stderr)
    exit(64)
}

let parsed: (Options, [String])
do {
    parsed = try parseArguments(CommandLine.arguments)
} catch let parseError as ParseError {
    printUsageError(parseError)
} catch {
    var stderr = StandardError()
    print("trasher: \(error.localizedDescription)", to: &stderr)
    exit(1)
}

let (options, paths) = parsed

if options.showHelp {
    var stdout = StandardOutput()
    printHelp(to: &stdout)
    exit(0)
}

if paths.isEmpty {
    printUsageError(.missingOperand)
}

exit(run(options: options, paths: paths))
