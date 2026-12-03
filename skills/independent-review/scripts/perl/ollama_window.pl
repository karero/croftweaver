# The window a local model is loaded with (ollama_via_api): the /api/ps reply on stdin, the model as
# the argument; prints that model's context_length, or nothing when the model is not listed.
use 5.010;
use JSON::PP;

local $/; my $j = eval { JSON::PP->new->utf8->decode(scalar <STDIN>) };
exit 0 unless ref $j eq "HASH" && ref $j->{models} eq "ARRAY";
my $m = $ARGV[0];
for my $x (@{ $j->{models} }) {
  next unless ref $x eq "HASH";
  next unless grep { defined && ($_ eq $m || $_ eq "$m:latest") } $x->{name}, $x->{model};
  print "$x->{context_length}\n" if defined $x->{context_length};
  last;
}
