# tree_sitter.ring
# Complete Tree-sitter bindings for Ring via ring-cffi.
# Based on the official tree_sitter/api.h (ABI v15).
#
# Usage:
#   load "cffi.ring"
#   load "tree_sitter.ring"

# ============================================================
# Struct layout (from api.h):
#
#   TSNode        { uint32_t context[4]; const void *id; const TSTree *tree }
#                 64-bit: 4×4 + 8 + 8 = 32 bytes
#
#   TSTreeCursor  { const void *tree; const void *id; uint32_t context[3] }
#                 64-bit: 8 + 8 + 3×4 = 28 bytes
#
#   TSPoint       { uint32_t row; uint32_t column }  — 8 bytes
#
#   TSRange       { TSPoint start_point; TSPoint end_point;
#                   uint32_t start_byte; uint32_t end_byte }  — 24 bytes
#
#   TSInputEdit   { uint32_t start_byte; uint32_t old_end_byte; uint32_t new_end_byte;
#                   TSPoint start_point; TSPoint old_end_point; TSPoint new_end_point }
#
#   TSQueryCapture { TSNode node; uint32_t index }
#
#   TSQueryMatch  { uint32_t id; uint16_t pattern_index; uint16_t capture_count;
#                   const TSQueryCapture *captures }
# ============================================================

Class TreeSitterLib

    ffi  = NULL

    # struct type handles
    tTSNode         = NULL
    tTSPoint        = NULL
    tTSRange        = NULL
    tTSInputEdit    = NULL
    tTSTreeCursor   = NULL
    tTSQueryCapture = NULL
    tTSQueryMatch   = NULL

    # Parser
    fParserNew            = NULL
    fParserDelete         = NULL
    fParserLanguage       = NULL
    fParserSetLanguage    = NULL
    fParserReset          = NULL
    fParserParseString    = NULL
    fParserParseStringEnc = NULL

    # Tree
    fTreeCopy             = NULL
    fTreeDelete           = NULL
    fTreeRootNode         = NULL
    fTreeLanguage         = NULL
    fTreeEdit             = NULL
    fTreeGetChangedRanges = NULL

    # Node
    fNodeType                        = NULL
    fNodeSymbol                      = NULL
    fNodeGrammarType                 = NULL
    fNodeGrammarSymbol               = NULL
    fNodeStartByte                   = NULL
    fNodeEndByte                     = NULL
    fNodeStartPoint                  = NULL
    fNodeEndPoint                    = NULL
    fNodeString                      = NULL
    fNodeIsNull                      = NULL
    fNodeIsNamed                     = NULL
    fNodeIsMissing                   = NULL
    fNodeIsExtra                     = NULL
    fNodeHasChanges                  = NULL
    fNodeHasError                    = NULL
    fNodeIsError                     = NULL
    fNodeParseState                  = NULL
    fNodeNextParseState              = NULL
    fNodeParent                      = NULL
    fNodeChildWithDescendant         = NULL
    fNodeChild                       = NULL
    fNodeNamedChild                  = NULL
    fNodeChildCount                  = NULL
    fNodeNamedChildCount             = NULL
    fNodeDescendantCount             = NULL
    fNodeChildByFieldName            = NULL
    fNodeChildByFieldId              = NULL
    fNodeFieldNameForChild           = NULL
    fNodeFieldNameForNamedChild      = NULL
    fNodeNextSibling                 = NULL
    fNodePrevSibling                 = NULL
    fNodeNextNamedSibling            = NULL
    fNodePrevNamedSibling            = NULL
    fNodeFirstChildForByte           = NULL
    fNodeFirstNamedChildForByte      = NULL
    fNodeDescendantForByteRange      = NULL
    fNodeNamedDescendantForByteRange = NULL
    fNodeEq                          = NULL
    fNodeEdit                        = NULL

    # TreeCursor
    fCursorNew                     = NULL
    fCursorDelete                  = NULL
    fCursorReset                   = NULL
    fCursorResetTo                 = NULL
    fCursorCopy                    = NULL
    fCursorCurrentNode             = NULL
    fCursorCurrentFieldName        = NULL
    fCursorCurrentFieldId          = NULL
    fCursorGotoParent              = NULL
    fCursorGotoNextSibling         = NULL
    fCursorGotoPreviousSibling     = NULL
    fCursorGotoFirstChild          = NULL
    fCursorGotoLastChild           = NULL
    fCursorGotoDescendant          = NULL
    fCursorCurrentDescendantIndex  = NULL
    fCursorCurrentDepth            = NULL
    fCursorGotoFirstChildForByte   = NULL
    fCursorGotoFirstChildForPoint  = NULL

    # Query
    fQueryNew                 = NULL
    fQueryDelete              = NULL
    fQueryPatternCount        = NULL
    fQueryCaptureCount        = NULL
    fQueryStringCount         = NULL
    fQueryStartByteForPattern = NULL
    fQueryEndByteForPattern   = NULL
    fQueryCaptureNameForId    = NULL
    fQueryStringValueForId    = NULL
    fQueryDisableCapture      = NULL
    fQueryDisablePattern      = NULL

    # QueryCursor
    fQueryCursorNew                 = NULL
    fQueryCursorDelete              = NULL
    fQueryCursorExec                = NULL
    fQueryCursorNextMatch           = NULL
    fQueryCursorNextCapture         = NULL
    fQueryCursorSetByteRange        = NULL
    fQueryCursorSetPointRange       = NULL
    fQueryCursorSetMaxStartDepth    = NULL
    fQueryCursorMatchLimit          = NULL
    fQueryCursorSetMatchLimit       = NULL
    fQueryCursorDidExceedMatchLimit = NULL
    fQueryCursorRemoveMatch         = NULL

    # Language
    fLangSymbolCount   = NULL
    fLangFieldCount    = NULL
    fLangSymbolForName = NULL
    fLangSymbolName    = NULL
    fLangSymbolType    = NULL
    fLangFieldNameForId = NULL
    fLangFieldIdForName = NULL
    fLangAbiVersion    = NULL
    fLangName          = NULL
    fLangNextState     = NULL

    # stdlib
    fFreeString = NULL

    func init(cLibPath)
        if cLibPath = NULL
            if isWindows()
                cLibPath = "tree-sitter.dll"
            but isMacOS()
                cLibPath = "libtree-sitter.dylib"
            else
                cLibPath = "libtree-sitter.so.0"
            ok
        ok
        ffi = new FFI(cLibPath)
        _defineStructs()
        _bindFunctions()

    func _defineStructs()
        # TSPoint { uint32_t row; uint32_t column }
        tTSPoint = ffi.defineStruct("TSPoint", [
            ["row",    "uint32"],
            ["column", "uint32"]
        ])

        # TSNode { uint32_t context[4]; const void *id; const TSTree *tree }
        # The 4-element uint32 array is expanded into 4 named fields.
        tTSNode = ffi.defineStruct("TSNode", [
            ["ctx0", "uint32"],
            ["ctx1", "uint32"],
            ["ctx2", "uint32"],
            ["ctx3", "uint32"],
            ["id",   "ptr"],
            ["tree", "ptr"]
        ])

        # TSTreeCursor { const void *tree; const void *id; uint32_t context[3] }
        tTSTreeCursor = ffi.defineStruct("TSTreeCursor", [
            ["tree", "ptr"],
            ["id",   "ptr"],
            ["ctx0", "uint32"],
            ["ctx1", "uint32"],
            ["ctx2", "uint32"]
        ])

        # TSRange { TSPoint start_point; TSPoint end_point;
        #           uint32_t start_byte; uint32_t end_byte }
        # TSPoint is inlined (ring-cffi requires flat structs).
        tTSRange = ffi.defineStruct("TSRange", [
            ["start_row",    "uint32"],
            ["start_column", "uint32"],
            ["end_row",      "uint32"],
            ["end_column",   "uint32"],
            ["start_byte",   "uint32"],
            ["end_byte",     "uint32"]
        ])

        # TSInputEdit { uint32_t start_byte; uint32_t old_end_byte; uint32_t new_end_byte;
        #               TSPoint start_point; TSPoint old_end_point; TSPoint new_end_point }
        tTSInputEdit = ffi.defineStruct("TSInputEdit", [
            ["start_byte",     "uint32"],
            ["old_end_byte",   "uint32"],
            ["new_end_byte",   "uint32"],
            ["start_row",      "uint32"],
            ["start_column",   "uint32"],
            ["old_end_row",    "uint32"],
            ["old_end_column", "uint32"],
            ["new_end_row",    "uint32"],
            ["new_end_column", "uint32"]
        ])

        # TSQueryCapture { TSNode node; uint32_t index }
        # TSNode is inlined.
        tTSQueryCapture = ffi.defineStruct("TSQueryCapture", [
            ["node_ctx0", "uint32"],
            ["node_ctx1", "uint32"],
            ["node_ctx2", "uint32"],
            ["node_ctx3", "uint32"],
            ["node_id",   "ptr"],
            ["node_tree", "ptr"],
            ["index",     "uint32"]
        ])

        # TSQueryMatch { uint32_t id; uint16_t pattern_index; uint16_t capture_count;
        #                const TSQueryCapture *captures }
        tTSQueryMatch = ffi.defineStruct("TSQueryMatch", [
            ["id",            "uint32"],
            ["pattern_index", "uint16"],
            ["capture_count", "uint16"],
            ["captures",      "ptr"]
        ])

    func _bindFunctions()
        # Parser
        fParserNew            = ffi.cFunc("ts_parser_new",    "ptr",  [])
        fParserDelete         = ffi.cFunc("ts_parser_delete", "void", ["ptr"])
        fParserLanguage       = ffi.cFunc("ts_parser_language", "ptr", ["ptr"])
        fParserSetLanguage    = ffi.cFunc("ts_parser_set_language", "bool", ["ptr","ptr"])
        fParserReset          = ffi.cFunc("ts_parser_reset",  "void", ["ptr"])
        fParserParseString    = ffi.cFunc("ts_parser_parse_string",
                                    "ptr", ["ptr","ptr","string","uint32"])
        fParserParseStringEnc = ffi.cFunc("ts_parser_parse_string_encoding",
                                    "ptr", ["ptr","ptr","string","uint32","int"])

        # Tree
        fTreeCopy          = ffi.cFunc("ts_tree_copy",     "ptr",  ["ptr"])
        fTreeDelete        = ffi.cFunc("ts_tree_delete",   "void", ["ptr"])
        fTreeRootNode      = ffi.cFunc("ts_tree_root_node", tTSNode, ["ptr"])
        fTreeLanguage      = ffi.cFunc("ts_tree_language", "ptr",   ["ptr"])
        fTreeEdit          = ffi.cFunc("ts_tree_edit",     "void",  ["ptr","ptr"])
        fTreeGetChangedRanges = ffi.cFunc("ts_tree_get_changed_ranges",
                                    "ptr", ["ptr","ptr","ptr"])

        # Node — all by-value: TSNode passed/returned as tTSNode handle
        fNodeType          = ffi.cFunc("ts_node_type",          "string",  [tTSNode])
        fNodeSymbol        = ffi.cFunc("ts_node_symbol",        "uint16",  [tTSNode])
        fNodeGrammarType   = ffi.cFunc("ts_node_grammar_type",  "string",  [tTSNode])
        fNodeGrammarSymbol = ffi.cFunc("ts_node_grammar_symbol","uint16",  [tTSNode])
        fNodeStartByte     = ffi.cFunc("ts_node_start_byte",    "uint32",  [tTSNode])
        fNodeEndByte       = ffi.cFunc("ts_node_end_byte",      "uint32",  [tTSNode])
        fNodeStartPoint    = ffi.cFunc("ts_node_start_point",   tTSPoint,  [tTSNode])
        fNodeEndPoint      = ffi.cFunc("ts_node_end_point",     tTSPoint,  [tTSNode])
        fNodeString        = ffi.cFunc("ts_node_string",        "ptr",     [tTSNode])
        fNodeIsNull        = ffi.cFunc("ts_node_is_null",       "bool",    [tTSNode])
        fNodeIsNamed       = ffi.cFunc("ts_node_is_named",      "bool",    [tTSNode])
        fNodeIsMissing     = ffi.cFunc("ts_node_is_missing",    "bool",    [tTSNode])
        fNodeIsExtra       = ffi.cFunc("ts_node_is_extra",      "bool",    [tTSNode])
        fNodeHasChanges    = ffi.cFunc("ts_node_has_changes",   "bool",    [tTSNode])
        fNodeHasError      = ffi.cFunc("ts_node_has_error",     "bool",    [tTSNode])
        fNodeIsError       = ffi.cFunc("ts_node_is_error",      "bool",    [tTSNode])
        fNodeParseState    = ffi.cFunc("ts_node_parse_state",   "uint16",  [tTSNode])
        fNodeNextParseState= ffi.cFunc("ts_node_next_parse_state","uint16",[tTSNode])
        fNodeParent        = ffi.cFunc("ts_node_parent",        tTSNode,   [tTSNode])
        fNodeChildWithDescendant = ffi.cFunc("ts_node_child_with_descendant",
                                       tTSNode, [tTSNode, tTSNode])
        fNodeChild              = ffi.cFunc("ts_node_child",         tTSNode,  [tTSNode,"uint32"])
        fNodeNamedChild         = ffi.cFunc("ts_node_named_child",   tTSNode,  [tTSNode,"uint32"])
        fNodeChildCount         = ffi.cFunc("ts_node_child_count",   "uint32", [tTSNode])
        fNodeNamedChildCount    = ffi.cFunc("ts_node_named_child_count","uint32",[tTSNode])
        fNodeDescendantCount    = ffi.cFunc("ts_node_descendant_count","uint32", [tTSNode])
        fNodeChildByFieldName   = ffi.cFunc("ts_node_child_by_field_name",
                                       tTSNode, [tTSNode,"string","uint32"])
        fNodeChildByFieldId     = ffi.cFunc("ts_node_child_by_field_id",
                                       tTSNode, [tTSNode,"uint16"])
        fNodeFieldNameForChild      = ffi.cFunc("ts_node_field_name_for_child",
                                           "string",[tTSNode,"uint32"])
        fNodeFieldNameForNamedChild = ffi.cFunc("ts_node_field_name_for_named_child",
                                           "string",[tTSNode,"uint32"])
        fNodeNextSibling             = ffi.cFunc("ts_node_next_sibling",             tTSNode,[tTSNode])
        fNodePrevSibling             = ffi.cFunc("ts_node_prev_sibling",             tTSNode,[tTSNode])
        fNodeNextNamedSibling        = ffi.cFunc("ts_node_next_named_sibling",       tTSNode,[tTSNode])
        fNodePrevNamedSibling        = ffi.cFunc("ts_node_prev_named_sibling",       tTSNode,[tTSNode])
        fNodeFirstChildForByte       = ffi.cFunc("ts_node_first_child_for_byte",     tTSNode,[tTSNode,"uint32"])
        fNodeFirstNamedChildForByte  = ffi.cFunc("ts_node_first_named_child_for_byte",tTSNode,[tTSNode,"uint32"])
        fNodeDescendantForByteRange       = ffi.cFunc("ts_node_descendant_for_byte_range",
                                               tTSNode,[tTSNode,"uint32","uint32"])
        fNodeNamedDescendantForByteRange  = ffi.cFunc("ts_node_named_descendant_for_byte_range",
                                               tTSNode,[tTSNode,"uint32","uint32"])
        fNodeEq   = ffi.cFunc("ts_node_eq",   "bool", [tTSNode, tTSNode])
        fNodeEdit = ffi.cFunc("ts_node_edit", "void", ["ptr","ptr"])

        # TreeCursor — cursor functions take TSTreeCursor* (pointer), not by value,
        # except for ts_tree_cursor_new and ts_tree_cursor_copy which return by value.
        fCursorNew    = ffi.cFunc("ts_tree_cursor_new",    tTSTreeCursor, [tTSNode])
        fCursorDelete = ffi.cFunc("ts_tree_cursor_delete", "void",        ["ptr"])
        fCursorReset  = ffi.cFunc("ts_tree_cursor_reset",  "void",        ["ptr",tTSNode])
        fCursorResetTo= ffi.cFunc("ts_tree_cursor_reset_to","void",       ["ptr","ptr"])
        fCursorCopy   = ffi.cFunc("ts_tree_cursor_copy",   tTSTreeCursor, ["ptr"])
        fCursorCurrentNode      = ffi.cFunc("ts_tree_cursor_current_node",     tTSNode, ["ptr"])
        fCursorCurrentFieldName = ffi.cFunc("ts_tree_cursor_current_field_name","string",["ptr"])
        fCursorCurrentFieldId   = ffi.cFunc("ts_tree_cursor_current_field_id", "uint16",["ptr"])
        fCursorGotoParent            = ffi.cFunc("ts_tree_cursor_goto_parent",             "bool",["ptr"])
        fCursorGotoNextSibling       = ffi.cFunc("ts_tree_cursor_goto_next_sibling",       "bool",["ptr"])
        fCursorGotoPreviousSibling   = ffi.cFunc("ts_tree_cursor_goto_previous_sibling",   "bool",["ptr"])
        fCursorGotoFirstChild        = ffi.cFunc("ts_tree_cursor_goto_first_child",        "bool",["ptr"])
        fCursorGotoLastChild         = ffi.cFunc("ts_tree_cursor_goto_last_child",         "bool",["ptr"])
        fCursorGotoDescendant        = ffi.cFunc("ts_tree_cursor_goto_descendant",         "void",["ptr","uint32"])
        fCursorCurrentDescendantIndex= ffi.cFunc("ts_tree_cursor_current_descendant_index","uint32",["ptr"])
        fCursorCurrentDepth          = ffi.cFunc("ts_tree_cursor_current_depth",           "uint32",["ptr"])
        fCursorGotoFirstChildForByte = ffi.cFunc("ts_tree_cursor_goto_first_child_for_byte","int64",["ptr","uint32"])
        fCursorGotoFirstChildForPoint= ffi.cFunc("ts_tree_cursor_goto_first_child_for_point","int64",["ptr",tTSPoint])

        # Query
        fQueryNew     = ffi.cFunc("ts_query_new",    "ptr",  ["ptr","string","uint32","ptr","ptr"])
        fQueryDelete  = ffi.cFunc("ts_query_delete", "void", ["ptr"])
        fQueryPatternCount = ffi.cFunc("ts_query_pattern_count","uint32",["ptr"])
        fQueryCaptureCount = ffi.cFunc("ts_query_capture_count","uint32",["ptr"])
        fQueryStringCount  = ffi.cFunc("ts_query_string_count", "uint32",["ptr"])
        fQueryStartByteForPattern = ffi.cFunc("ts_query_start_byte_for_pattern","uint32",["ptr","uint32"])
        fQueryEndByteForPattern   = ffi.cFunc("ts_query_end_byte_for_pattern",  "uint32",["ptr","uint32"])
        fQueryCaptureNameForId    = ffi.cFunc("ts_query_capture_name_for_id","string",["ptr","uint32","ptr"])
        fQueryStringValueForId    = ffi.cFunc("ts_query_string_value_for_id","string",["ptr","uint32","ptr"])
        fQueryDisableCapture      = ffi.cFunc("ts_query_disable_capture","void",["ptr","string","uint32"])
        fQueryDisablePattern      = ffi.cFunc("ts_query_disable_pattern", "void",["ptr","uint32"])

        # QueryCursor
        fQueryCursorNew     = ffi.cFunc("ts_query_cursor_new",    "ptr", [])
        fQueryCursorDelete  = ffi.cFunc("ts_query_cursor_delete", "void",["ptr"])
        fQueryCursorExec    = ffi.cFunc("ts_query_cursor_exec",   "void",["ptr","ptr",tTSNode])
        fQueryCursorNextMatch   = ffi.cFunc("ts_query_cursor_next_match",  "bool",["ptr","ptr"])
        fQueryCursorNextCapture = ffi.cFunc("ts_query_cursor_next_capture","bool",["ptr","ptr","ptr"])
        fQueryCursorSetByteRange  = ffi.cFunc("ts_query_cursor_set_byte_range", "bool",["ptr","uint32","uint32"])
        fQueryCursorSetPointRange = ffi.cFunc("ts_query_cursor_set_point_range","bool",["ptr",tTSPoint,tTSPoint])
        fQueryCursorSetMaxStartDepth    = ffi.cFunc("ts_query_cursor_set_max_start_depth","void",["ptr","uint32"])
        fQueryCursorMatchLimit          = ffi.cFunc("ts_query_cursor_match_limit",     "uint32",["ptr"])
        fQueryCursorSetMatchLimit       = ffi.cFunc("ts_query_cursor_set_match_limit", "void",  ["ptr","uint32"])
        fQueryCursorDidExceedMatchLimit = ffi.cFunc("ts_query_cursor_did_exceed_match_limit","bool",["ptr"])
        fQueryCursorRemoveMatch         = ffi.cFunc("ts_query_cursor_remove_match","void",["ptr","uint32"])

        # Language
        fLangSymbolCount    = ffi.cFunc("ts_language_symbol_count",    "uint32",["ptr"])
        fLangFieldCount     = ffi.cFunc("ts_language_field_count",     "uint32",["ptr"])
        fLangSymbolForName  = ffi.cFunc("ts_language_symbol_for_name", "uint16",["ptr","string","uint32","bool"])
        fLangSymbolName     = ffi.cFunc("ts_language_symbol_name",     "string", ["ptr","uint16"])
        fLangSymbolType     = ffi.cFunc("ts_language_symbol_type",     "int",    ["ptr","uint16"])
        fLangFieldNameForId = ffi.cFunc("ts_language_field_name_for_id","string",["ptr","uint16"])
        fLangFieldIdForName = ffi.cFunc("ts_language_field_id_for_name","uint16",["ptr","string","uint32"])
        fLangAbiVersion     = ffi.cFunc("ts_language_abi_version",     "uint32", ["ptr"])
        fLangName           = ffi.cFunc("ts_language_name",            "string", ["ptr"])
        fLangNextState      = ffi.cFunc("ts_language_next_state",      "uint16", ["ptr","uint16","uint16"])

        fFreeString = ffi.cFunc("free", "void", ["ptr"])

    func isWindows()
        try  return substr(lower(sysinfo()), "windows") > 0
        catch  return false  done

    func isMacOS()
        try  return substr(lower(sysinfo()), "darwin") > 0
        catch  return false  done

# ============================================================
# TSPoint value object
# ============================================================
Class TSPoint
    row    = 0
    column = 0

    func init(nRow, nCol)
        row    = nRow
        column = nCol

    func toString()
        return row + ":" + column

# ============================================================
# TSParser
# ============================================================
Class TSParser
    _lib = NULL
    _ptr = NULL

    func init(lib)
        _lib = lib
        _ptr = lib.ffi.invoke(lib.fParserNew, [])
        if lib.ffi.isNullPtr(_ptr)
            raise("ts_parser_new() failed")
        ok

    func language()
        return _lib.ffi.invoke(_lib.fParserLanguage, [_ptr])

    func setLanguage(pLang)
        if !_lib.ffi.invoke(_lib.fParserSetLanguage, [_ptr, pLang])
            raise("ts_parser_set_language() failed: ABI version mismatch")
        ok

    func reset()
        _lib.ffi.invoke(_lib.fParserReset, [_ptr])

    func parseString(cSource)
        return _parse(cSource, NULL)

    func parseStringOld(cSource, pOldTree)
        return _parse(cSource, pOldTree)

    # encoding: 0=UTF-8, 1=UTF-16LE, 2=UTF-16BE
    func parseStringEncoding(cSource, pOldTree, nEncoding)
        pOld = pOldTree
        if pOld = NULL  pOld = _lib.ffi.nullptr()  ok
        pTree = _lib.ffi.invoke(_lib.fParserParseStringEnc,
                    [_ptr, pOld, cSource, len(cSource), nEncoding])
        if _lib.ffi.isNullPtr(pTree)
            raise("ts_parser_parse_string_encoding() returned NULL")
        ok
        return new TSTree(_lib, pTree)

    func _parse(cSource, pOldTree)
        pOld = pOldTree
        if pOld = NULL  pOld = _lib.ffi.nullptr()  ok
        pTree = _lib.ffi.invoke(_lib.fParserParseString,
                    [_ptr, pOld, cSource, len(cSource)])
        if _lib.ffi.isNullPtr(pTree)
            raise("ts_parser_parse_string() returned NULL")
        ok
        return new TSTree(_lib, pTree)

    func delete()
        if _ptr != NULL
            _lib.ffi.invoke(_lib.fParserDelete, [_ptr])
            _ptr = NULL
        ok

# ============================================================
# TSTree
# ============================================================
Class TSTree
    _lib = NULL
    _ptr = NULL

    func init(lib, ptr)
        _lib = lib
        _ptr = ptr

    func rootNode()
        # ts_tree_root_node returns TSNode by value; ring-cffi gives us a
        # pointer to the heap-allocated copy when return type = struct handle.
        pNode = _lib.ffi.invoke(_lib.fTreeRootNode, [_ptr])
        return new TSNode(_lib, pNode)

    func language()
        return _lib.ffi.invoke(_lib.fTreeLanguage, [_ptr])

    func copy()
        return new TSTree(_lib, _lib.ffi.invoke(_lib.fTreeCopy, [_ptr]))

    # aEdit = [startByte, oldEndByte, newEndByte,
    #          startRow, startCol, oldEndRow, oldEndCol, newEndRow, newEndCol]
    func edit(aEdit)
        pE = _lib.ffi.allocStruct(_lib.tTSInputEdit, aEdit)
        _lib.ffi.invoke(_lib.fTreeEdit, [_ptr, pE])
        _lib.ffi.free(pE)

    # Returns a list of TSRange value lists compared against oNewTree.
    func getChangedRanges(oNewTree)
        pLen    = _lib.ffi.allocUint32(0)
        pRanges = _lib.ffi.invoke(_lib.fTreeGetChangedRanges, [_ptr, oNewTree._ptr, pLen])
        nLen    = _lib.ffi.readUint32(pLen)
        _lib.ffi.free(pLen)
        aResult = []
        nSz = _lib.ffi.sizeofStruct(_lib.tTSRange)
        for i = 0 to nLen - 1
            pR = _lib.ffi.ptrAdd(pRanges, i * nSz)
            add(aResult, _lib.ffi.readStruct(_lib.tTSRange, pR))
        next
        _lib.ffi.free(pRanges)
        return aResult

    func rawPtr()   return _ptr

    func delete()
        if _ptr != NULL
            _lib.ffi.invoke(_lib.fTreeDelete, [_ptr])
            _ptr = NULL
        ok

# ============================================================
# TSNode
# ring-cffi stores the by-value TSNode in a heap-allocated buffer and
# returns a pointer to it. We keep that pointer in _p and pass it
# to every node function.
# ============================================================
Class TSNode
    _lib = NULL
    _p   = NULL   # pointer to heap-allocated TSNode struct

    func init(lib, pNode)
        _lib = lib
        _p   = pNode

    func rawPtr()  return _p

    # identity
    func isNull()      return _lib.ffi.invoke(_lib.fNodeIsNull,    [_p])
    func isNamed()     return _lib.ffi.invoke(_lib.fNodeIsNamed,   [_p])
    func isMissing()   return _lib.ffi.invoke(_lib.fNodeIsMissing, [_p])
    func isExtra()     return _lib.ffi.invoke(_lib.fNodeIsExtra,   [_p])
    func hasChanges()  return _lib.ffi.invoke(_lib.fNodeHasChanges,[_p])
    func hasError()    return _lib.ffi.invoke(_lib.fNodeHasError,  [_p])
    func isError()     return _lib.ffi.invoke(_lib.fNodeIsError,   [_p])
    func eq(o)         return _lib.ffi.invoke(_lib.fNodeEq,        [_p, o._p])

    # type
    func nodeType()       return _lib.ffi.invoke(_lib.fNodeType,         [_p])
    func symbol()         return _lib.ffi.invoke(_lib.fNodeSymbol,       [_p])
    func grammarType()    return _lib.ffi.invoke(_lib.fNodeGrammarType,  [_p])
    func grammarSymbol()  return _lib.ffi.invoke(_lib.fNodeGrammarSymbol,[_p])
    func parseState()     return _lib.ffi.invoke(_lib.fNodeParseState,   [_p])
    func nextParseState() return _lib.ffi.invoke(_lib.fNodeNextParseState,[_p])

    # source positions
    func startByte()  return _lib.ffi.invoke(_lib.fNodeStartByte, [_p])
    func endByte()    return _lib.ffi.invoke(_lib.fNodeEndByte,   [_p])

    func startPoint()
        pPt = _lib.ffi.invoke(_lib.fNodeStartPoint, [_p])
        return _pt(pPt)

    func endPoint()
        pPt = _lib.ffi.invoke(_lib.fNodeEndPoint, [_p])
        return _pt(pPt)

    func _pt(pPt)
        a = _lib.ffi.readStruct(_lib.tTSPoint, pPt)
        return new TSPoint(a[1], a[2])

    func sourceText(cSrc)
        return substr(cSrc, startByte() + 1, endByte() - startByte())

    # S-expression (malloc'd by C — we free it)
    func toString()
        pStr = _lib.ffi.invoke(_lib.fNodeString, [_p])
        cRes = _lib.ffi.ptrToString(pStr)
        _lib.ffi.invoke(_lib.fFreeString, [pStr])
        return cRes

    # counts
    func childCount()       return _lib.ffi.invoke(_lib.fNodeChildCount,      [_p])
    func namedChildCount()  return _lib.ffi.invoke(_lib.fNodeNamedChildCount, [_p])
    func descendantCount()  return _lib.ffi.invoke(_lib.fNodeDescendantCount, [_p])

    # navigation — all return a new TSNode
    func parent()
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fNodeParent, [_p]))

    func child(n)
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fNodeChild, [_p, n]))

    func namedChild(n)
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fNodeNamedChild, [_p, n]))

    func childByFieldName(cName)
        return new TSNode(_lib,
            _lib.ffi.invoke(_lib.fNodeChildByFieldName, [_p, cName, len(cName)]))

    func childByFieldId(nId)
        return new TSNode(_lib,
            _lib.ffi.invoke(_lib.fNodeChildByFieldId, [_p, nId]))

    func childWithDescendant(oDesc)
        return new TSNode(_lib,
            _lib.ffi.invoke(_lib.fNodeChildWithDescendant, [_p, oDesc._p]))

    func nextSibling()
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fNodeNextSibling, [_p]))

    func prevSibling()
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fNodePrevSibling, [_p]))

    func nextNamedSibling()
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fNodeNextNamedSibling, [_p]))

    func prevNamedSibling()
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fNodePrevNamedSibling, [_p]))

    func firstChildForByte(nByte)
        return new TSNode(_lib,
            _lib.ffi.invoke(_lib.fNodeFirstChildForByte, [_p, nByte]))

    func firstNamedChildForByte(nByte)
        return new TSNode(_lib,
            _lib.ffi.invoke(_lib.fNodeFirstNamedChildForByte, [_p, nByte]))

    func descendantForByteRange(nS, nE)
        return new TSNode(_lib,
            _lib.ffi.invoke(_lib.fNodeDescendantForByteRange, [_p, nS, nE]))

    func namedDescendantForByteRange(nS, nE)
        return new TSNode(_lib,
            _lib.ffi.invoke(_lib.fNodeNamedDescendantForByteRange, [_p, nS, nE]))

    # field names
    func fieldNameForChild(n)
        return _lib.ffi.invoke(_lib.fNodeFieldNameForChild, [_p, n])

    func fieldNameForNamedChild(n)
        return _lib.ffi.invoke(_lib.fNodeFieldNameForNamedChild, [_p, n])

    # bulk accessors
    func children()
        a = []  n = childCount()
        for i = 0 to n-1  add(a, child(i))  next
        return a

    func namedChildren()
        a = []  n = namedChildCount()
        for i = 0 to n-1  add(a, namedChild(i))  next
        return a

    # recursive depth-first walk over named nodes
    # calls cFuncName(oNode, nDepth) for every node
    func walk(cFuncName, nDepth)
        if nDepth = NULL  nDepth = 0  ok
        call cFuncName(self, nDepth)
        n = namedChildCount()
        for i = 0 to n-1
            namedChild(i).walk(cFuncName, nDepth + 1)
        next

    # collect all descendants (incl. self) whose nodeType() = cType
    func findByType(cType)
        a = []
        _collectByType(cType, a)
        return a

    func _collectByType(cType, a)
        if nodeType() = cType  add(a, self)  ok
        n = namedChildCount()
        for i = 0 to n-1
            namedChild(i)._collectByType(cType, a)
        next

    # create a TSTreeCursor starting at this node
    func cursor()
        return tsCursorAt(_lib, self)

    # in-place node edit (rarely needed — use ts_tree_edit instead)
    # aEdit = same format as TSTree.edit()
    func edit(aEdit)
        pE = _lib.ffi.allocStruct(_lib.tTSInputEdit, aEdit)
        _lib.ffi.invoke(_lib.fNodeEdit, [_p, pE])
        _lib.ffi.free(pE)

# ============================================================
# TSTreeCursor — memory-efficient tree traversal
# The C API passes TSTreeCursor by pointer for all mutation functions.
# We heap-allocate the struct once and keep its pointer in _p.
# ============================================================
Class TSTreeCursor
    _lib = NULL
    _p   = NULL   # pointer to heap-allocated TSTreeCursor struct

    func init(lib, pCursor)
        _lib = lib
        _p   = pCursor

    func currentNode()
        return new TSNode(_lib, _lib.ffi.invoke(_lib.fCursorCurrentNode, [_p]))

    func currentFieldName()
        return _lib.ffi.invoke(_lib.fCursorCurrentFieldName, [_p])

    func currentFieldId()
        return _lib.ffi.invoke(_lib.fCursorCurrentFieldId, [_p])

    func currentDepth()
        return _lib.ffi.invoke(_lib.fCursorCurrentDepth, [_p])

    func currentDescendantIndex()
        return _lib.ffi.invoke(_lib.fCursorCurrentDescendantIndex, [_p])

    func gotoParent()
        return _lib.ffi.invoke(_lib.fCursorGotoParent, [_p])

    func gotoFirstChild()
        return _lib.ffi.invoke(_lib.fCursorGotoFirstChild, [_p])

    func gotoLastChild()
        return _lib.ffi.invoke(_lib.fCursorGotoLastChild, [_p])

    func gotoNextSibling()
        return _lib.ffi.invoke(_lib.fCursorGotoNextSibling, [_p])

    func gotoPreviousSibling()
        return _lib.ffi.invoke(_lib.fCursorGotoPreviousSibling, [_p])

    func gotoDescendant(nIndex)
        _lib.ffi.invoke(_lib.fCursorGotoDescendant, [_p, nIndex])

    func gotoFirstChildForByte(nByte)
        return _lib.ffi.invoke(_lib.fCursorGotoFirstChildForByte, [_p, nByte])

    func reset(oNode)
        _lib.ffi.invoke(_lib.fCursorReset, [_p, oNode._p])

    func resetTo(oOther)
        _lib.ffi.invoke(_lib.fCursorResetTo, [_p, oOther._p])

    func copy()
        pCopy = _lib.ffi.invoke(_lib.fCursorCopy, [_p])
        return new TSTreeCursor(_lib, pCopy)

    # Walk the entire subtree calling cFuncName(oNode, cFieldName, nDepth)
    # for every node (named and anonymous) using the cursor for efficiency.
    func walkAll(cFuncName, nDepth)
        if nDepth = NULL  nDepth = 0  ok
        call cFuncName(currentNode(), currentFieldName(), nDepth)
        if gotoFirstChild()
            walkAll(cFuncName, nDepth + 1)
            while gotoNextSibling()
                walkAll(cFuncName, nDepth + 1)
            end
            gotoParent()
        ok

    func delete()
        if _p != NULL
            _lib.ffi.invoke(_lib.fCursorDelete, [_p])
            _p = NULL
        ok

# ============================================================
# TSQuery
# ============================================================
Class TSQuery
    _lib = NULL
    _ptr = NULL

    func init(lib, ptr)
        _lib = lib
        _ptr = ptr

    func patternCount()  return _lib.ffi.invoke(_lib.fQueryPatternCount, [_ptr])
    func captureCount()  return _lib.ffi.invoke(_lib.fQueryCaptureCount, [_ptr])
    func stringCount()   return _lib.ffi.invoke(_lib.fQueryStringCount,  [_ptr])

    func startByteForPattern(n)
        return _lib.ffi.invoke(_lib.fQueryStartByteForPattern, [_ptr, n])

    func endByteForPattern(n)
        return _lib.ffi.invoke(_lib.fQueryEndByteForPattern, [_ptr, n])

    func captureNameForId(n)
        pLen = _lib.ffi.allocUint32(0)
        cName = _lib.ffi.invoke(_lib.fQueryCaptureNameForId, [_ptr, n, pLen])
        _lib.ffi.free(pLen)
        return cName

    func stringValueForId(n)
        pLen = _lib.ffi.allocUint32(0)
        cVal = _lib.ffi.invoke(_lib.fQueryStringValueForId, [_ptr, n, pLen])
        _lib.ffi.free(pLen)
        return cVal

    func disableCapture(cName)
        _lib.ffi.invoke(_lib.fQueryDisableCapture, [_ptr, cName, len(cName)])

    func disablePattern(n)
        _lib.ffi.invoke(_lib.fQueryDisablePattern, [_ptr, n])

    func delete()
        if _ptr != NULL
            _lib.ffi.invoke(_lib.fQueryDelete, [_ptr])
            _ptr = NULL
        ok

# ============================================================
# TSQueryCursor
# ============================================================
Class TSQueryCursor
    _lib = NULL
    _ptr = NULL

    func init(lib)
        _lib = lib
        _ptr = lib.ffi.invoke(lib.fQueryCursorNew, [])

    func exec(oQuery, oNode)
        _lib.ffi.invoke(_lib.fQueryCursorExec, [_ptr, oQuery._ptr, oNode._p])

    func setByteRange(nStart, nEnd)
        return _lib.ffi.invoke(_lib.fQueryCursorSetByteRange, [_ptr, nStart, nEnd])

    func setMaxStartDepth(n)
        _lib.ffi.invoke(_lib.fQueryCursorSetMaxStartDepth, [_ptr, n])

    func matchLimit()      return _lib.ffi.invoke(_lib.fQueryCursorMatchLimit, [_ptr])
    func setMatchLimit(n)  _lib.ffi.invoke(_lib.fQueryCursorSetMatchLimit, [_ptr, n])

    func didExceedMatchLimit()
        return _lib.ffi.invoke(_lib.fQueryCursorDidExceedMatchLimit, [_ptr])

    func removeMatch(nId)
        _lib.ffi.invoke(_lib.fQueryCursorRemoveMatch, [_ptr, nId])

    # Iterate all matches and return a Ring list of QueryMatch objects.
    func allMatches(oQuery)
        aResults = []
        pMatch   = _lib.ffi.allocStruct(_lib.tTSQueryMatch, [0,0,0,_lib.ffi.nullptr()])
        while _lib.ffi.invoke(_lib.fQueryCursorNextMatch, [_ptr, pMatch])
            add(aResults, _readMatch(pMatch, oQuery))
        end
        _lib.ffi.free(pMatch)
        return aResults

    func _readMatch(pMatch, oQuery)
        a = _lib.ffi.readStruct(_lib.tTSQueryMatch, pMatch)
        # a = [id, pattern_index, capture_count, captures_ptr]
        nCapCount = a[3]
        pCaptures = a[4]
        oM = new QueryMatch
        oM.id           = a[1]
        oM.patternIndex = a[2]
        oM.captures     = []
        nCapSz = _lib.ffi.sizeofStruct(_lib.tTSQueryCapture)
        for i = 0 to nCapCount - 1
            pCap = _lib.ffi.ptrAdd(pCaptures, i * nCapSz)
            ac   = _lib.ffi.readStruct(_lib.tTSQueryCapture, pCap)
            # ac = [node_ctx0, node_ctx1, node_ctx2, node_ctx3, node_id, node_tree, index]
            pNode = _lib.ffi.allocStruct(_lib.tTSNode,
                        [ac[1], ac[2], ac[3], ac[4], ac[5], ac[6]])
            oC = new QueryCapture
            oC.node         = new TSNode(_lib, pNode)
            oC.captureIndex = ac[7]
            oC.captureName  = oQuery.captureNameForId(ac[7])
            add(oM.captures, oC)
        next
        return oM

    func delete()
        if _ptr != NULL
            _lib.ffi.invoke(_lib.fQueryCursorDelete, [_ptr])
            _ptr = NULL
        ok

# value objects for query results
Class QueryMatch
    id           = 0
    patternIndex = 0
    captures     = []

Class QueryCapture
    node         = NULL
    captureIndex = 0
    captureName  = ""

# ============================================================
# Top-level helper functions
# ============================================================

# Load a language grammar shared library and return its TSLanguage* pointer.
#   pLang = tsLoadLanguage("libtree-sitter-json.so", "tree_sitter_json")
func tsLoadLanguage(cLibPath, cEntryPoint)
    pLib = cffi_load(cLibPath)
    if cffi_isnull(pLib)
        raise("Could not load grammar: " + cLibPath)
    ok
    pSym = cffi_sym(pLib, cEntryPoint)
    if cffi_isnull(pSym)
        raise("Symbol not found: " + cEntryPoint + " in " + cLibPath)
    ok
    oFn = cffi_funcptr(pSym, "ptr", [])
    return cffi_invoke(oFn, [])

# One-shot parse. Returns a ParseResult with .parser .tree .root .source
func tsParse(oLib, pLang, cSource)
    oParser = new TSParser(oLib)
    oParser.setLanguage(pLang)
    oTree = oParser.parseString(cSource)
    oR = new ParseResult
    oR.lib    = oLib
    oR.parser = oParser
    oR.tree   = oTree
    oR.root   = oTree.rootNode()
    oR.source = cSource
    return oR

# Create a TSTreeCursor starting at oNode.
func tsCursorAt(oLib, oNode)
    pCursor = oLib.ffi.invoke(oLib.fCursorNew, [oNode._p])
    return new TSTreeCursor(oLib, pCursor)

# Compile a query, run it on oNode, return all QueryMatch objects.
# Frees the TSQuery and TSQueryCursor automatically.
#   aMatches = tsQuery(oLib, pLang, oRoot, "(identifier) @name")
func tsQuery(oLib, pLang, oNode, cQuerySource)
    pErrOff  = oLib.ffi.allocUint32(0)
    pErrType = oLib.ffi.allocUint32(0)
    pQ = oLib.ffi.invoke(oLib.fQueryNew,
             [pLang, cQuerySource, len(cQuerySource), pErrOff, pErrType])
    nOff  = oLib.ffi.readUint32(pErrOff)
    nType = oLib.ffi.readUint32(pErrType)
    oLib.ffi.free(pErrOff)
    oLib.ffi.free(pErrType)
    if oLib.ffi.isNullPtr(pQ)
        raise("ts_query_new() failed at byte " + nOff + " (error type " + nType + ")")
    ok
    oQuery   = new TSQuery(oLib, pQ)
    oCursor  = new TSQueryCursor(oLib)
    oCursor.exec(oQuery, oNode)
    aMatches = oCursor.allMatches(oQuery)
    oCursor.delete()
    oQuery.delete()
    return aMatches

Class ParseResult
    lib    = NULL
    parser = NULL
    tree   = NULL
    root   = NULL
    source = ""

    func delete()
        if tree   != NULL  tree.delete()    ok
        if parser != NULL  parser.delete()  ok
