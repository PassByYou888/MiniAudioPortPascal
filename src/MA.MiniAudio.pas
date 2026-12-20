{ ****************************************************************************** }
{ * Z.MiniAudio                                                             * }
{ * ------------------------------------------------------------------------ * }
{ * Build/verification unit for the whole library.                           * }
{ *                                                                          * }
{ * Delphi does not re-export identifiers across units, so applications must  * }
{ * list the concrete units they use (Z.MiniAudio.Device, ...Wav, ...). This  * }
{ * unit exists so a single compile of it proves that every unit of the port  * }
{ * still builds together on a given target.                                  * }
{ *                                                                          * }
{ * Pascal port of miniaudio 0.11.26 (https://github.com/mackron/miniaudio).  * }
{ * The public API keeps miniaudio's naming so the C documentation stays      * }
{ * applicable; Pascal friendly aliases are provided where they help.         * }
{ ****************************************************************************** }

unit MA.MiniAudio;

{$DEFINE FPC_DELPHI_MODE}
{$I MA.Define.inc}

interface

uses
  MA.MiniAudio.Types,
  MA.MiniAudio.Utils,
  MA.MiniAudio.Convert,
  MA.MiniAudio.RingBuffer,
  MA.MiniAudio.DataSource,
  MA.MiniAudio.PcmSource,
  MA.MiniAudio.Wav,
  MA.MiniAudio.Flac,
  MA.MiniAudio.Mp3,
  MA.MiniAudio.AAC,
  MA.MiniAudio.Opus,
  MA.MiniAudio.Decoder,
  MA.MiniAudio.Encoder,
  MA.MiniAudio.ResourceManager,
  MA.MiniAudio.Generation,
  MA.MiniAudio.ChannelConverter,
  MA.MiniAudio.Engine,
  MA.MiniAudio.Spatializer,
  MA.MiniAudio.NodeGraph,
  MA.MiniAudio.Resampler,
  MA.MiniAudio.Filters,
  MA.MiniAudio.Gain,
  MA.MiniAudio.Vfs,
  MA.MiniAudio.Jobs,
  MA.MiniAudio.PagedBuffer,
  MA.MiniAudio.Pcm,
  MA.MiniAudio.Device;

const
  { Version of the Pascal port. The upstream C version is reported separately
    so bug reports can tell the two apart. }
  MA_PASCAL_PORT_VERSION = '1.0.0';
  MA_UPSTREAM_VERSION    = '0.11.26';

implementation

end.
