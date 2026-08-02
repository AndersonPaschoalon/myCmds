#!/usr/bin/env python3

import argparse
import sys
from pathlib import Path
from pypdf import PdfWriter

def main():
    # 1. Setup argument parser
    parser = argparse.ArgumentParser(description="Merge multiple PDF files into a single PDF.")
    parser.add_argument(
        'inputs', 
        nargs='+', 
        help="A list of PDF files to merge, or a single directory containing PDFs."
    )
    parser.add_argument(
        '-o', '--output', 
        default='merged_pdf.pdf', 
        help="Output file name. Default is 'merged_pdf.pdf'"
    )

    args = parser.parse_args()
    pdf_files = []

    # 2. Determine if the input is a single directory or a list of files
    if len(args.inputs) == 1 and Path(args.inputs[0]).is_dir():
        dir_path = Path(args.inputs[0])
        # Find all .pdf files in the directory (non-recursive) and sort alphabetically
        pdf_files = sorted([f for f in dir_path.glob('*.pdf') if f.is_file()])
        
        if not pdf_files:
            print(f"Error: No PDF files found in directory '{dir_path}'.")
            sys.exit(1)
    else:
        # Process as a list of individual files
        for item in args.inputs:
            file_path = Path(item)
            
            if file_path.is_dir():
                print(f"Error: '{item}' is a directory. Please provide either a list of files OR a single directory, not both.")
                sys.exit(1)
            if not file_path.exists():
                print(f"Error: File '{item}' does not exist.")
                sys.exit(1)
            if file_path.suffix.lower() != '.pdf':
                print(f"Error: File '{item}' is not a .pdf file.")
                sys.exit(1)
                
            pdf_files.append(file_path)

    # 3. Merge the PDFs
    print(f"Merging {len(pdf_files)} files...")
    merger = PdfWriter()

    try:
        for pdf in pdf_files:
            print(f" -> Adding: {pdf.name}")
            merger.append(pdf)
        
        # 4. Write to the output file
        output_path = Path(args.output)
        with open(output_path, "wb") as out_file:
            merger.write(out_file)
            
        print(f"\nSuccess! Merged PDF saved as: {output_path}")

    except Exception as e:
        print(f"\nAn error occurred during merging: {e}")
        sys.exit(1)
    finally:
        merger.close()

if __name__ == "__main__":
    main()