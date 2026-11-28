classdef test_gpu_short_name < mandelbrot_test_case
% TEST_GPU_SHORT_NAME  Unit tests for GPU_SHORT_NAME, a GPU's name for the GPU checkbox.
%   results = runtests('tests/test_gpu_short_name.m')
%
%   Vendor and brand words at the front (NVIDIA, GeForce, AMD, Radeon, Intel) and the
%   marks (R) and (TM) must go; a line name that tells cards apart (Quadro, Tesla, RTX,
%   RX, Arc) must stay; a name that is nothing but those words must come back whole,
%   trimmed. MANDELBROT_GUI's own label is tested by TEST_MANDELBROT_GUI.
%
% See also GPU_SHORT_NAME, MANDELBROT_GUI, MANDELBROT_TEST_CASE

    methods (Test)
        function drops_vendor_and_brand_prefixes(test_case)
            % {name, short name}
            cases = {
                'NVIDIA GeForce RTX 4080', 'RTX 4080'
                'NVIDIA GeForce GTX 1080 Ti', 'GTX 1080 Ti'
                'NVIDIA RTX A6000', 'RTX A6000'
                'Quadro RTX 5000', 'Quadro RTX 5000'
                'NVIDIA Quadro RTX 5000', 'Quadro RTX 5000'
                'Tesla V100-SXM2-16GB', 'Tesla V100-SXM2-16GB'
                'NVIDIA Tesla V100-PCIE-32GB', 'Tesla V100-PCIE-32GB'
                'AMD Radeon RX 9070 XT', 'RX 9070 XT'
                'Radeon RX 7900 XTX', 'RX 7900 XTX'
                'Intel(R) Arc(TM) A770 Graphics', 'Arc A770 Graphics'
                'nvidia geforce rtx 3060', 'rtx 3060'
                '  NVIDIA GeForce RTX 4090  ', 'RTX 4090'
                'NVIDIA', 'NVIDIA'
                'AMD Radeon', 'Radeon'};
            for row = cases'
                [name, expected] = row{:};
                short = gpu_short_name(name);
                test_case.verifyClass(short, 'char', name);
                test_case.verifyEqual(short, expected, sprintf('"%s"', name));
            end
            test_case.verifyEqual(gpu_short_name("NVIDIA GeForce RTX 4080"), 'RTX 4080', ...
                'a string scalar');
        end
    end
end
