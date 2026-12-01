/*
 * Intel ACPI Component Architecture
 * AML/ASL+ Disassembler version 20260408 (32-bit version)
 * Copyright (c) 2000 - 2026 Intel Corporation
 * 
 * Disassembling to symbolic ASL+ operators
 *
 * Disassembly of F:/EFI/OC/ACPI/SSDT-LID0.aml
 *
 * Original Table Header:
 *     Signature        "SSDT"
 *     Length           0x00000048 (72)
 *     Revision         0x02
 *     Checksum         0xAC
 *     OEM ID           "HJQ"
 *     OEM Table ID     "LID0"
 *     OEM Revision     0x00000001 (1)
 *     Compiler ID      "INTL"
 *     Compiler Version 0x20260408 (539362312)
 */
DefinitionBlock ("", "SSDT", 2, "HJQ", "LID0", 0x00000001)
{
    External (_SB_.LID0, DeviceObj)

    Scope (_SB.LID0)
    {
        Method (_LID, 0, NotSerialized)  // _LID: Lid Status
        {
            Return (One)
        }
    }
}

