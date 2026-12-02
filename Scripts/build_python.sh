#!/bin/bash

cd $HG_ROOT/Source/python
rm -rf hanguang.egg-info build dist
python -m build
pip install .
rm -rf hanguang.egg-info build dist
