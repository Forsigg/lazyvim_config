#!/usr/bin/env python3
"""
Script to generate implementation of ABC classes by class name.
"""

import re
import sys
import subprocess
import os
from typing import List, Tuple


def find_abc_class_file_simple(class_name: str) -> str:
    """Find the file containing the ABC class using simple file traversal."""
    # Walk through current directory and subdirectories
    for root, dirs, files in os.walk('.'):
        # Skip hidden directories
        dirs[:] = [d for d in dirs if not d.startswith('.')]

        for file in files:
            if file.endswith('.py'):
                file_path = os.path.join(root, file)
                try:
                    with open(file_path, 'r', encoding='utf-8') as f:
                        content = f.read()
                        # Check if class definition with ABC inheritance exists
                        pattern = rf'^class {class_name}\(ABC\):'
                        if re.search(pattern, content, re.MULTILINE):
                            return file_path
                except Exception:
                    continue

    raise FileNotFoundError(f"Could not find file containing ABC class '{class_name}'")


def extract_abstract_methods(file_path: str) -> List[Tuple[str, str, str, str]]:
    """Extract abstract methods from ABC class file."""
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    # Find the ABC class definition
    class_match = re.search(r'class\s+(\w+)\(ABC\):', content)
    if not class_match:
        raise ValueError('No ABC class found in the file')

    class_name = class_match.group(1)

    # Find all abstract methods
    methods = []

    # Pattern to match async def methods with @abstractmethod decorator
    method_pattern = r'@abstractmethod\s+async\s+def\s+(\w+)\(([^)]*)\)(\s*->\s*[^:\n]*)?:\s*(?:\n\s*""".*?""")?\s+raise\s+NotImplementedError'

    # Find all method definitions
    method_matches = list(
        re.finditer(
            r'@abstractmethod\s+async\s+def\s+(\w+)\(([^)]*)\)(\s*->\s*[^:\n]*)?:',
            content,
            re.DOTALL,
        )
    )

    for match in method_matches:
        method_name = match.group(1)
        args = match.group(2).strip() if match.group(2) else ''
        return_type = match.group(3).strip() if match.group(3) else ''

        # Try to extract docstring
        docstring_start = match.end()
        docstring_end = content.find('raise NotImplementedError', docstring_start)

        if docstring_end != -1:
            # Extract everything between method definition and raise NotImplementedError
            method_content = content[match.start() : docstring_end]
            docstring_match = re.search(r'""".*?"""', method_content, re.DOTALL)
            docstring = docstring_match.group(0) if docstring_match else ''
        else:
            docstring = ''

        methods.append((method_name, args, return_type, docstring))

    return methods


def generate_implementation(
    class_name: str, methods: List[Tuple[str, str, str, str]]
) -> str:
    """Generate implementation of ABC class."""
    impl_class_name = f'{class_name}Impl'

    # Start building the implementation
    implementation = f'class {impl_class_name}({class_name}):\n\n'

    for method_name, args, return_type, docstring in methods:
        # Build method signature
        if args:
            method_signature = f'async def {method_name}({args}){return_type}:'
        else:
            method_signature = f'async def {method_name}(){return_type}:'

        # Handle docstring - properly format it with newlines
        if docstring:
            # Clean up the docstring
            cleaned_docstring = docstring.replace('"""', '').strip()
            # Split into lines and reformat with proper indentation
            lines = cleaned_docstring.split('\n')
            formatted_docstring = '        """' + lines[0].strip()
            # Add empty line between function description and parameters
            if len(lines) > 1:
                formatted_docstring += '\n'
            for line in lines[1:]:
                if line.strip():
                    formatted_docstring += '\n        ' + line.strip()
            formatted_docstring += '\n        """'
        else:
            formatted_docstring = '        """TODO: Implement this method."""'

        # Add method to implementation
        implementation += f'    {method_signature}\n'
        implementation += f'{formatted_docstring}\n'
        implementation += '        pass\n\n'

    return implementation


def main():
    """Main function to process ABC class file."""
    if len(sys.argv) != 2:
        print('Usage: python implement_abc.py <class_name>', file=sys.stderr)
        sys.exit(1)

    class_name = sys.argv[1]

    try:
        # Find the file containing the ABC class
        file_path = find_abc_class_file_simple(class_name)

        # Extract abstract methods
        methods = extract_abstract_methods(file_path)

        # Generate implementation
        implementation = generate_implementation(class_name, methods)

        # Print the generated implementation (without debug info)
        print(implementation)

    except FileNotFoundError as e:
        print(f'Error: {str(e)}', file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(f'Error processing file: {str(e)}', file=sys.stderr)
        sys.exit(1)


if __name__ == '__main__':
    main()
