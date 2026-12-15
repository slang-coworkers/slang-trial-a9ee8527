//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// A `case` or `default` label must appear directly in the body of its `switch`.
// A label nested in a block or in another statement of that body is an error;
// it must not be lowered as an extra (possibly duplicate) case, or crash the compiler.

RWStructuredBuffer<int> output;

void nestedInBlock(int x)
{
    switch (x)
    {
    case 0:
        {
            case 0:
//CHECK:    ^^^^ error E30606
//CHECK:    ^^^^ 'case' cannot be nested in a block or another statement inside a 'switch'
            output[0] = 1;
        }
        break;
    }
}

void nestedInIf(int x, int y)
{
    switch (x)
    {
    case 0:
        output[0] = 1;
        if (y == 0)
        {
            case 1:
//CHECK:    ^^^^ error E30606
//CHECK:    ^^^^ 'case' cannot be nested in a block or another statement inside a 'switch'
            output[0] = 2;
        }
        break;
    }
}

void nestedInLoop(int x)
{
    switch (x)
    {
    case 0:
        for (int i = 0; i < 2; i++)
            case 1:
//CHECK:    ^^^^ error E30606
//CHECK:    ^^^^ 'case' cannot be nested in a block or another statement inside a 'switch'
        break;
    }
}

void nestedInLabelledStatement(int x)
{
    switch (x)
    {
    case 0:
    outer:
            case 1:
//CHECK:    ^^^^ error E30606
//CHECK:    ^^^^ 'case' cannot be nested in a block or another statement inside a 'switch'
        break;
    }
}

void defaultNestedInBlock(int x)
{
    switch (x)
    {
    default:
        {
            default:
//CHECK:    ^^^^^^^ error E30608
//CHECK:    ^^^^^^^ 'default' cannot be nested in a block or another statement inside a 'switch'
            output[0] = 3;
        }
        break;
    }
}

void allLabelsInNestedBlock(int x)
{
    switch (x)
    {
        {
            case 0:
//CHECK:    ^^^^ error E30606
//CHECK:    ^^^^ 'case' cannot be nested in a block or another statement inside a 'switch'
            output[0] = 4;
            break;
            default:
//CHECK:    ^^^^^^^ error E30608
//CHECK:    ^^^^^^^ 'default' cannot be nested in a block or another statement inside a 'switch'
            break;
        }
    }
}

// The value of a misplaced label is still checked.
void nestedWithInvalidValue(int x)
{
    switch (x)
    {
    case 0:
        {
            case undefinedValue:
//CHECK:    ^^^^ error E30606
//CHECK:    ^^^^ 'case' cannot be nested in a block or another statement inside a 'switch'
//CHECK:         ^^^^^^^^^^^^^^ error E30015
//CHECK:         ^^^^^^^^^^^^^^ undefined identifier 'undefinedValue'
//CHECK:         ^^^^^^^^^^^^^^ expression does not evaluate to a compile-time constant
            output[0] = 5;
        }
        break;
    }
}

// A block or a nested `switch` inside a case is fine; the inner labels belong to the inner `switch`.
void validNesting(int x, int y)
{
    switch (x)
    {
    case 0:
        {
            switch (y)
            {
            case 1:
                output[0] = 6;
                break;
            default:
                break;
            }
        }
        break;
    default:
        break;
    }
}
