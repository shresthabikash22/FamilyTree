#!/bin/bash
swipl -g "
    consult(familytree),
    run_all,
    halt
" -t halt